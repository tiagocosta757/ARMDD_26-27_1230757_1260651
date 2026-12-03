-- stg_clean_suppliers: Tabela de transformação e consolidação (secção 5.2)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_clean_suppliers', N'U') IS NULL
    CREATE TABLE [dbo].[stg_clean_suppliers]
    (
        [supplier_number]     INT NOT NULL,                             -- Identificador do fornecedor na fonte
        [supplier_name]       VARCHAR(100) NULL,                        -- Nome do fornecedor limpo
        [supplier_type]       VARCHAR(30) NULL,                         -- Tipo de fornecedor
        [taxpayer_number]     VARCHAR(20) NULL,                         -- Número de contribuinte
        [address]             VARCHAR(150) NULL,                        -- Morada do fornecedor
        [city]                VARCHAR(50) NULL,                         -- Cidade do fornecedor
        [postal_code]         VARCHAR(10) NULL,                         -- Código postal extraído de zip_code
        [zone_code]           INT NULL,                                 -- Código da zona geográfica
        [zone_name]           VARCHAR(50) NULL,                         -- Designação da zona obtida por junção com stg_zones
        [nationality]         VARCHAR(50) NULL,                         -- Nacionalidade do fornecedor
        [payment_days]        INT NULL,                                 -- Prazo de pagamento acordado
        [source_update_date]  DATE NULL,                                -- Data de referência da alteração para controlo de SCD
        CONSTRAINT [PK_stg_clean_suppliers] PRIMARY KEY CLUSTERED ([supplier_number])
    );
