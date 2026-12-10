-- stg_customer_duplicates: tabela de trabalho com o resultado da deteção de duplicados (secção 6.2.1)
-- Preenchida pelo Data Flow "Detect Duplicates" do package Load Dim_Customer, com uma linha por cliente
-- do lote que foi comparado:
--   * duplicado exato de um cliente existente (Lookup):         existing_number preenchido, match_type 'Exato'
--   * duplicado aproximado de um cliente existente (Fuzzy Lookup): existing_number preenchido, match_type 'Aproximado'
--   * restantes, agrupados entre si (Fuzzy Grouping):            group_key preenchido, match_type 'Lote'
-- É esvaziada no início do package.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_customer_duplicates', N'U') IS NULL
    CREATE TABLE [dbo].[stg_customer_duplicates]
    (
        [customer_number]  INT NOT NULL,              -- Cliente do lote
        [existing_number]  INT NULL,                  -- Cliente já consolidado de que é duplicado
        [group_key]        INT NULL,                  -- Grupo atribuído pelo Fuzzy Grouping (_key_out)
        [match_type]       VARCHAR(20) NULL,          -- Exato, Aproximado ou Lote
        [similarity]       REAL NULL,                 -- Semelhança calculada pelo componente
        CONSTRAINT [PK_stg_customer_duplicates] PRIMARY KEY CLUSTERED ([customer_number])
    );
