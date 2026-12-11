-- dbo.usp_clean_sales: transformação e limpeza das vendas (secções 3.2, 6.2.2 a 6.2.4 e 6.4)
-- Executado pelo package Load Fact_Sales. Trabalha sobre o lote atual de stg_invoices e
-- stg_invoice_lines e prepara stg_clean_sales, que é a origem da Fact_Sales.
-- 1. Faturas: cliente canónico (stg_customer_map), empregado, moeda ISO (EURO -> EUR), frete
--    recuperado por total_for_vat - products_total quando o shipping_cost diverge, taxa de câmbio
--    da data da fatura (stg_exchange_rates) e validação. Rejeições em err_invoices.
-- 2. Linhas: correção do sinal (quantity/unit_price negativos com line_total positivo e coerente),
--    produto e fornecedor (stg_clean_products), validação, repartição do frete em partes iguais pelo
--    número de linhas da fatura original, truncada à terceira casa decimal, com o resíduo distribuído
--    uma milésima de cada vez pelas primeiras linhas, e conversão para Euro.
--    Rejeições em err_invoice_lines (as linhas de uma fatura rejeitada são rejeitadas em cascata).
-- 3. stg_clean_sales: inserção ou atualização das linhas válidas com estado 'Pendente'.
--    Linhas já existentes que passaram a ser rejeitadas ficam com estado 'Rejeitada'.
CREATE OR ALTER PROCEDURE [dbo].[usp_clean_sales]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    ---------------------------------------------------------------------------
    -- 1. Faturas
    ---------------------------------------------------------------------------
    SELECT i.invoice_stamp_id AS src_invoice_stamp_id,
           LTRIM(RTRIM(i.invoice_stamp_id)) AS invoice_stamp_id,
           i.invoice_date,
           m.canonical_customer_number AS customer_number,
           CAST(i.employee AS INT) AS employee_number,
           x.currency_code,
           x.freight,
           r.exchange_rate,
           CASE
               WHEN i.invoice_date IS NULL OR i.products_total < 0 OR i.shipping_cost < 0
                    OR i.total_for_vat < 0 OR i.vat_value < 0 OR i.final_total < 0 THEN 'INV_INVALID_VAL'
               WHEN cc.customer_number IS NULL                    THEN 'INV_FK_CUST'
               WHEN e.employee_number IS NULL                     THEN 'INV_FK_EMP'
               WHEN r.exchange_rate IS NULL                       THEN 'INV_NO_RATE'
               WHEN x.freight IS NULL OR x.freight <> ROUND(x.freight, 3) THEN 'INV_FREIGHT_PREC'
           END AS error_code
    INTO #inv
    FROM dbo.stg_invoices AS i
    CROSS APPLY (SELECT
            CASE UPPER(LTRIM(RTRIM(i.currency))) WHEN 'EURO' THEN 'EUR'
                 ELSE UPPER(LTRIM(RTRIM(i.currency))) END AS currency_code,
            CASE WHEN ABS(i.shipping_cost - (i.total_for_vat - i.products_total)) > 0.001
                 THEN i.total_for_vat - i.products_total
                 ELSE i.shipping_cost END AS freight) AS x
    LEFT JOIN dbo.stg_customer_map AS m ON m.original_customer_number = CAST(i.customer AS INT)
    LEFT JOIN dbo.stg_clean_customers AS cc ON cc.customer_number = m.canonical_customer_number
    LEFT JOIN dbo.stg_clean_employees AS e ON e.employee_number = CAST(i.employee AS INT)
    LEFT JOIN dbo.stg_exchange_rates AS r
           ON r.rate_date = i.invoice_date
          AND r.source_currency_code = x.currency_code
          AND r.destination_currency_code = 'EUR';

    ---------------------------------------------------------------------------
    -- 2. Linhas
    ---------------------------------------------------------------------------
    SELECT l.invoice_line_stamp_id AS src_invoice_line_stamp_id,
           LTRIM(RTRIM(l.invoice_line_stamp_id)) AS invoice_line_stamp_id,
           v.invoice_stamp_id,
           v.invoice_date,
           LTRIM(RTRIM(l.product)) AS product_reference,
           v.customer_number,
           p.supplier_number,
           v.employee_number,
           v.currency_code,
           s.quantity,
           s.unit_price,
           l.line_total,
           l.line_vat,
           v.freight,
           v.exchange_rate,
           -- número de linhas da fatura original e posição da linha (para o resíduo do frete)
           COUNT(*) OVER (PARTITION BY l.invoice_stamp_id) AS n_lines,
           ROW_NUMBER() OVER (PARTITION BY l.invoice_stamp_id ORDER BY l.invoice_line_stamp_id) AS line_pos,
           CASE
               WHEN v.invoice_stamp_id IS NULL OR v.error_code IS NOT NULL THEN 'LIN_FK_INV'
               WHEN p.product_reference IS NULL                             THEN 'LIN_FK_PROD'
               WHEN l.quantity IS NULL OR l.unit_price IS NULL OR l.line_total IS NULL OR l.line_vat IS NULL
                    OR s.quantity < 0 OR s.unit_price < 0
                    OR ABS(s.quantity * s.unit_price - l.line_total) > 0.01  THEN 'LIN_INVALID_VAL'
           END AS error_code
    INTO #lin
    FROM dbo.stg_invoice_lines AS l
    LEFT JOIN #inv AS v ON v.invoice_stamp_id = LTRIM(RTRIM(l.invoice_stamp_id))
    LEFT JOIN dbo.stg_clean_products AS p ON p.product_reference = LTRIM(RTRIM(l.product))
    -- correção do sinal: só quando line_total é positivo e coerente com o produto dos módulos
    CROSS APPLY (SELECT
            CASE WHEN c.fix = 1 THEN ABS(l.quantity)   ELSE l.quantity   END AS quantity,
            CASE WHEN c.fix = 1 THEN ABS(l.unit_price) ELSE l.unit_price END AS unit_price
        FROM (SELECT CASE WHEN (l.quantity < 0 OR l.unit_price < 0) AND l.line_total > 0
                               AND ABS(ABS(l.quantity) * ABS(l.unit_price) - l.line_total) <= 0.01
                          THEN 1 ELSE 0 END AS fix) AS c) AS s;

    ---------------------------------------------------------------------------
    -- 3. Rejeições (não repete a mesma rejeição de um registo já rejeitado)
    ---------------------------------------------------------------------------
    INSERT INTO dbo.err_invoices
        (invoice_stamp_id, invoice_date, customer, employee, payment_date, currency, products_total,
         shipping_cost, total_for_vat, vat_value, final_total, create_date, create_time,
         last_update_date, last_update_time, error_code, error_description, rejected_at)
    SELECT i.invoice_stamp_id, i.invoice_date, i.customer, i.employee, i.payment_date, i.currency,
           i.products_total, i.shipping_cost, i.total_for_vat, i.vat_value, i.final_total,
           i.create_date, i.create_time, i.last_update_date, i.last_update_time,
           v.error_code,
           CASE v.error_code
               WHEN 'INV_INVALID_VAL'  THEN 'Data inválida ou valores de cabeçalho negativos'
               WHEN 'INV_FK_CUST'      THEN 'Cliente inexistente ou rejeitado'
               WHEN 'INV_FK_EMP'       THEN 'Empregado inexistente ou rejeitado'
               WHEN 'INV_NO_RATE'      THEN 'Moeda sem taxa de câmbio para EUR na data da fatura'
               WHEN 'INV_FREIGHT_PREC' THEN 'Custo de expedição com mais de três casas decimais'
           END,
           GETDATE()
    FROM dbo.stg_invoices AS i
    JOIN #inv AS v ON v.src_invoice_stamp_id = i.invoice_stamp_id
    WHERE v.error_code IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM dbo.err_invoices AS x
                      WHERE x.invoice_stamp_id = i.invoice_stamp_id
                        AND x.error_code = v.error_code
                        AND x.last_update_date = i.last_update_date
                        AND x.last_update_time = i.last_update_time);

    INSERT INTO dbo.err_invoice_lines
        (invoice_line_stamp_id, invoice_stamp_id, product, quantity, unit_price, line_total, line_vat,
         create_date, create_time, last_update_date, last_update_time,
         error_code, error_description, rejected_at)
    SELECT l.invoice_line_stamp_id, l.invoice_stamp_id, l.product, l.quantity, l.unit_price,
           l.line_total, l.line_vat, l.create_date, l.create_time, l.last_update_date, l.last_update_time,
           n.error_code,
           CASE n.error_code
               WHEN 'LIN_FK_INV'      THEN 'Linha de fatura inexistente ou rejeitada'
               WHEN 'LIN_FK_PROD'     THEN 'Produto inexistente ou rejeitado'
               WHEN 'LIN_INVALID_VAL' THEN 'Valores nulos ou incoerentes entre quantity, unit_price e line_total'
           END,
           GETDATE()
    FROM dbo.stg_invoice_lines AS l
    JOIN #lin AS n ON n.src_invoice_line_stamp_id = l.invoice_line_stamp_id
    WHERE n.error_code IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM dbo.err_invoice_lines AS x
                      WHERE x.invoice_line_stamp_id = l.invoice_line_stamp_id
                        AND x.error_code = n.error_code
                        AND x.last_update_date = l.last_update_date
                        AND x.last_update_time = l.last_update_time);

    UPDATE cs
    SET cs.load_status = 'Rejeitada'
    FROM dbo.stg_clean_sales AS cs
    JOIN #lin AS n ON n.invoice_line_stamp_id = cs.invoice_line_stamp_id
    WHERE n.error_code IS NOT NULL;

    ---------------------------------------------------------------------------
    -- 4. Linhas válidas: frete repartido, valores em Euro e stg_clean_sales
    ---------------------------------------------------------------------------
    SELECT n.invoice_line_stamp_id, n.invoice_stamp_id, n.invoice_date, n.product_reference,
           n.customer_number, n.supplier_number, n.employee_number, n.currency_code,
           CAST(n.quantity AS INT)                                AS quantity,
           CAST(ROUND(n.unit_price, 2) AS DECIMAL(12,2))          AS unit_price,
           CAST(ROUND(n.line_total, 2) AS DECIMAL(12,2))          AS value_without_vat,
           CAST(ROUND(n.line_vat, 2) AS DECIMAL(12,2))            AS vat_amount,
           CAST(ROUND(n.line_total, 2) + ROUND(n.line_vat, 2) AS DECIMAL(12,2)) AS value_with_vat,
           CAST(f.base + CASE WHEN n.line_pos <= f.residual THEN 0.001 ELSE 0 END AS DECIMAL(12,3))           AS allocated_freight,
           CAST(n.exchange_rate AS DECIMAL(12,6))                 AS exchange_rate,
           CAST(ROUND(ROUND(n.line_total, 2) * n.exchange_rate, 2) AS DECIMAL(12,2)) AS value_without_vat_eur,
           CAST(ROUND(ROUND(n.line_vat, 2) * n.exchange_rate, 2) AS DECIMAL(12,2))   AS vat_amount_eur,
           CAST(ROUND(ROUND(n.line_total, 2) * n.exchange_rate, 2)
              + ROUND(ROUND(n.line_vat, 2) * n.exchange_rate, 2) AS DECIMAL(12,2))   AS value_with_vat_eur,
           CAST(fe.base + CASE WHEN n.line_pos <= fe.residual THEN 0.001 ELSE 0 END AS DECIMAL(12,3))        AS allocated_freight_eur
    INTO #clean
    FROM #lin AS n
    -- frete na moeda original: quociente truncado à milésima e resíduo em milésimas
    CROSS APPLY (SELECT b.base,
                        CAST(ROUND((n.freight - b.base * n.n_lines) * 1000, 0) AS INT) AS residual
                 FROM (SELECT ROUND(n.freight / n.n_lines, 3, 1) AS base) AS b) AS f
    -- frete em Euro: frete da fatura convertido com três casas decimais e repartido com a mesma regra
    CROSS APPLY (SELECT b.base,
                        CAST(ROUND((b.total - b.base * n.n_lines) * 1000, 0) AS INT) AS residual
                 FROM (SELECT ROUND(n.freight * n.exchange_rate, 3) AS total,
                              ROUND(ROUND(n.freight * n.exchange_rate, 3) / n.n_lines, 3, 1) AS base) AS b) AS fe
    WHERE n.error_code IS NULL;

    MERGE dbo.stg_clean_sales AS t
    USING #clean AS s
    ON t.invoice_line_stamp_id = s.invoice_line_stamp_id
    WHEN MATCHED THEN
        UPDATE SET t.invoice_stamp_id      = s.invoice_stamp_id,
                   t.invoice_date          = s.invoice_date,
                   t.product_reference     = s.product_reference,
                   t.customer_number       = s.customer_number,
                   t.supplier_number       = s.supplier_number,
                   t.employee_number       = s.employee_number,
                   t.currency_code         = s.currency_code,
                   t.quantity              = s.quantity,
                   t.unit_price            = s.unit_price,
                   t.value_without_vat     = s.value_without_vat,
                   t.vat_amount            = s.vat_amount,
                   t.value_with_vat        = s.value_with_vat,
                   t.allocated_freight     = s.allocated_freight,
                   t.exchange_rate         = s.exchange_rate,
                   t.value_without_vat_eur = s.value_without_vat_eur,
                   t.vat_amount_eur        = s.vat_amount_eur,
                   t.value_with_vat_eur    = s.value_with_vat_eur,
                   t.allocated_freight_eur = s.allocated_freight_eur,
                   t.load_status           = 'Pendente',
                   t.loaded_at             = NULL
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (invoice_line_stamp_id, invoice_stamp_id, invoice_date, product_reference, customer_number,
                supplier_number, employee_number, currency_code, quantity, unit_price, value_without_vat,
                vat_amount, value_with_vat, allocated_freight, exchange_rate, value_without_vat_eur,
                vat_amount_eur, value_with_vat_eur, allocated_freight_eur, load_status, loaded_at)
        VALUES (s.invoice_line_stamp_id, s.invoice_stamp_id, s.invoice_date, s.product_reference, s.customer_number,
                s.supplier_number, s.employee_number, s.currency_code, s.quantity, s.unit_price, s.value_without_vat,
                s.vat_amount, s.value_with_vat, s.allocated_freight, s.exchange_rate, s.value_without_vat_eur,
                s.vat_amount_eur, s.value_with_vat_eur, s.allocated_freight_eur, 'Pendente', NULL);

    COMMIT TRANSACTION;
END;
