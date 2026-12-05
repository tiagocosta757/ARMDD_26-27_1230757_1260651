-- stg_customer_candidates: tabela de trabalho da deduplicação de clientes (secção 6.2.1)
-- Recebe, em cada execução, os clientes do lote atual que passaram a validação, já limpos.
-- É esvaziada no início do package Load Dim_Customer.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_customer_candidates', N'U') IS NULL
    CREATE TABLE [dbo].[stg_customer_candidates]
    (
        [customer_number]     INT NOT NULL,           -- Número do cliente na fonte
        [customer_name]       VARCHAR(100) NULL,      -- Nome limpo
        [customer_type]       VARCHAR(30) NULL,       -- Tipo de cliente
        [customer_segment]    VARCHAR(20) NULL,       -- Segmento comercial
        [taxpayer_number]     VARCHAR(20) NULL,       -- Contribuinte ('Não aplicável' se vazio ou só com zeros)
        [address]             VARCHAR(150) NULL,      -- Morada limpa
        [locality]            VARCHAR(50) NULL,       -- Localidade (clity)
        [postal_code]         VARCHAR(10) NULL,       -- Código postal extraído de zip_code
        [city]                VARCHAR(50) NULL,       -- Cidade extraída de zip_code
        [zone_code]           INT NULL,               -- Código da zona (0 quando omisso)
        [seller_number]       INT NULL,               -- Número do vendedor atribuído
        [payment_days]        INT NULL,               -- Prazo de pagamento
        [source_update_date]  DATE NULL,              -- Data mais recente entre criação e alteração
        [is_comparable]       BIT NOT NULL,           -- 0 nos clientes genéricos sem morada nem código postal
        CONSTRAINT [PK_stg_customer_candidates] PRIMARY KEY CLUSTERED ([customer_number])
    );
