-- dbo.usp_consolidate_customers: consolidação dos clientes duplicados (secção 6.2.1)
-- Executado pelo package Load Dim_Customer depois do Data Flow "Detect Duplicates".
-- 1. Identificador canónico de cada cliente do lote:
--      duplicado de um cliente existente (Exato ou Aproximado) -> o número desse cliente
--      (um cliente alterado que se encontra a si próprio na referência não é duplicado);
--      duplicado dentro do lote (mesmo grupo do Fuzzy Grouping)  -> o menor número do grupo;
--      sem duplicados                                             -> o próprio número.
-- 2. stg_customer_map: equivalência de cada cliente com o identificador canónico.
-- 3. stg_clean_customers: o cliente consolidado fica com os valores do registo mais recente do grupo
--    (o já consolidado só é substituído se o registo do lote for igual ou mais recente).
-- 4. Nome da zona e do vendedor atualizados em todos os clientes.
CREATE OR ALTER PROCEDURE [dbo].[usp_consolidate_customers]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    -- 1. Identificador canónico
    --    A referência do Lookup e do Fuzzy Lookup é stg_clean_customers, que inclui os clientes do lote
    --    que já existiam. Quando existing_number é o próprio número, o cliente não é duplicado.
    SELECT b.customer_number,
           CASE WHEN d.existing_number <> b.customer_number THEN d.existing_number
                WHEN d.group_key IS NOT NULL
                     THEN MIN(b.customer_number) OVER (PARTITION BY d.group_key)
                ELSE b.customer_number END AS canonical,
           CASE WHEN d.existing_number <> b.customer_number THEN d.match_type              -- Exato ou Aproximado
                WHEN d.group_key IS NOT NULL AND COUNT(*) OVER (PARTITION BY d.group_key) > 1
                     THEN CASE WHEN b.customer_number = MIN(b.customer_number) OVER (PARTITION BY d.group_key)
                               THEN 'Canónico' ELSE 'Duplicado no lote' END
                ELSE 'Único' END AS match_type
    INTO #map
    FROM dbo.stg_customer_candidates AS b
    LEFT JOIN dbo.stg_customer_duplicates AS d ON d.customer_number = b.customer_number;

    -- 2. stg_customer_map
    MERGE dbo.stg_customer_map AS t
    USING #map AS s
    ON t.original_customer_number = s.customer_number
    WHEN MATCHED THEN
        UPDATE SET t.canonical_customer_number = s.canonical,
                   t.is_duplicate = CASE WHEN s.customer_number <> s.canonical THEN 1 ELSE 0 END,
                   -- um canónico que voltou sozinho no lote mantém a indicação de canónico
                   t.match_type = CASE WHEN s.match_type = 'Único' AND t.match_type = 'Canónico'
                                       THEN t.match_type ELSE s.match_type END
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (original_customer_number, canonical_customer_number, is_duplicate, match_type)
        VALUES (s.customer_number, s.canonical,
                CASE WHEN s.customer_number <> s.canonical THEN 1 ELSE 0 END, s.match_type);

    -- 3. Registo mais recente de cada grupo (em caso de empate, o próprio canónico)
    SELECT x.*
    INTO #surv
    FROM (SELECT m.canonical, b.*,
                 ROW_NUMBER() OVER (PARTITION BY m.canonical
                                    ORDER BY b.source_update_date DESC,
                                             CASE WHEN b.customer_number = m.canonical THEN 0 ELSE 1 END,
                                             b.customer_number) AS rn
          FROM dbo.stg_customer_candidates AS b
          JOIN #map AS m ON m.customer_number = b.customer_number) AS x
    WHERE x.rn = 1;

    MERGE dbo.stg_clean_customers AS t
    USING #surv AS s
    ON t.customer_number = s.canonical
    WHEN MATCHED AND (t.source_update_date IS NULL OR s.source_update_date >= t.source_update_date) THEN
        UPDATE SET t.customer_name      = s.customer_name,
                   t.customer_type      = s.customer_type,
                   t.customer_segment   = s.customer_segment,
                   t.taxpayer_number    = s.taxpayer_number,
                   t.address            = s.address,
                   t.locality           = s.locality,
                   t.postal_code        = s.postal_code,
                   t.city               = s.city,
                   t.zone_code          = s.zone_code,
                   t.seller_number      = s.seller_number,
                   t.payment_days       = s.payment_days,
                   t.source_update_date = s.source_update_date
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (customer_number, customer_name, customer_type, customer_segment, taxpayer_number,
                address, locality, postal_code, city, zone_code, zone_name, assigned_seller,
                payment_days, source_update_date, seller_number)
        VALUES (s.canonical, s.customer_name, s.customer_type, s.customer_segment, s.taxpayer_number,
                s.address, s.locality, s.postal_code, s.city, s.zone_code, 'Não definido',
                'Sem vendedor atribuído', s.payment_days, s.source_update_date, s.seller_number);

    -- 4. Nome da zona e do vendedor em todos os clientes, para propagar alterações dessas tabelas
    IF EXISTS (SELECT 1 FROM dbo.stg_zones)
        UPDATE cc
        SET cc.zone_name = COALESCE(LTRIM(RTRIM(z.zone)), 'Não definido')
        FROM dbo.stg_clean_customers AS cc
        LEFT JOIN dbo.stg_zones AS z ON CAST(z.code AS INT) = cc.zone_code;

    UPDATE cc
    SET cc.assigned_seller = COALESCE(e.employee_name, 'Sem vendedor atribuído')
    FROM dbo.stg_clean_customers AS cc
    LEFT JOIN dbo.stg_clean_employees AS e ON e.employee_number = cc.seller_number;

    COMMIT TRANSACTION;
END;
