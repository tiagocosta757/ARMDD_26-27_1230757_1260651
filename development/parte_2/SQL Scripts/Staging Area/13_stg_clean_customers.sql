-- stg_clean_customers: Tabela de transformação e consolidação (secção 5.2)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_clean_customers', N'U') IS NULL
    CREATE TABLE [dbo].[stg_clean_customers]
    (
        [customer_number]     INT NOT NULL,                             -- Identificador canónico do cliente após deduplicação
        [customer_name]       VARCHAR(100) NULL,                        -- Nome do cliente limpo e normalizado
        [customer_type]       VARCHAR(30) NULL,                         -- Tipo de cliente
        [customer_segment]    VARCHAR(20) NULL,                         -- Segmento comercial do cliente
        [taxpayer_number]     VARCHAR(20) NULL,                         -- Número de contribuinte validado
        [address]             VARCHAR(150) NULL,                        -- Morada normalizada
        [locality]            VARCHAR(50) NULL,                         -- Localidade obtida do campo clity
        [postal_code]         VARCHAR(10) NULL,                         -- Código postal extraído de zip_code
        [city]                VARCHAR(50) NULL,                         -- Cidade extraída da designação postal de zip_code
        [zone_code]           INT NULL,                                 -- Código da zona geográfica
        [zone_name]           VARCHAR(50) NULL,                         -- Designação da zona obtida por junção com stg_zones
        [assigned_seller]     VARCHAR(100) NULL,                        -- Nome do vendedor atribuído ao cliente
        [payment_days]        INT NULL,                                 -- Prazo de pagamento acordado
        [source_update_date]  DATE NULL,                                -- Data de referência da alteração para controlo de SCD
        CONSTRAINT [PK_stg_clean_customers] PRIMARY KEY CLUSTERED ([customer_number])
    );
