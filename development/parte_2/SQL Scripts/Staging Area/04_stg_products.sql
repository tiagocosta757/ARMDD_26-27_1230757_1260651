-- stg_products: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_products', N'U') IS NULL
    CREATE TABLE [dbo].[stg_products]
    (
        [reference]           CHAR(18) NOT NULL,                        -- Referência do produto na fonte
        [designation]         CHAR(60) NULL,                            -- Designação do produto
        [family]              VARCHAR(18) NULL,                         -- Código da família do produto
        [stock]               NUMERIC(13,3) NULL,                       -- Quantidade em stock na fonte
        [current_sell_price]  NUMERIC(19,6) NULL,                       -- Preço de venda em vigor na fonte
        [supplyer]            NUMERIC(10,0) NULL,                       -- Identificador do fornecedor do produto
        [minimum_stock]       NUMERIC(13,3) NULL,                       -- Stock mínimo definido na fonte
        [category]            INT NULL,                                 -- Código da categoria do produto
        [classification]      VARCHAR(20) NULL,                         -- Classificação do produto na fonte
        [last_cost_price]     NUMERIC(19,6) NULL,                       -- Último preço de custo na fonte
        [vat_rate]            NUMERIC(2,0) NULL,                        -- Taxa de IVA aplicável ao produto
        [create_date]         DATE NULL,                                -- Data de criação do registo na fonte
        [create_time]         TIME(7) NULL,                             -- Hora de criação do registo na fonte
        [last_update_date]    DATE NULL,                                -- Data da última alteração do registo na fonte
        [last_update_time]    TIME(7) NULL,                             -- Hora da última alteração do registo na fonte
        [extracted_at]        DATETIME NOT NULL CONSTRAINT [DF_stg_products_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_products] PRIMARY KEY CLUSTERED ([reference])
    );
