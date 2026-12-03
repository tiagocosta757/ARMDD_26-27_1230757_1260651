-- err_products: Tabela de rejeição (secção 5.3)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.err_products', N'U') IS NULL
    CREATE TABLE [dbo].[err_products]
    (
        [error_id]            INT IDENTITY(1,1) NOT NULL,               -- Identificador sequencial do registo de rejeição
        [reference]           CHAR(18) NULL,                            -- Referência do produto na fonte
        [designation]         CHAR(60) NULL,                            -- Designação recebida na extração
        [family]              VARCHAR(18) NULL,                         -- Código da família recebido
        [stock]               NUMERIC(13,3) NULL,                       -- Stock recebido
        [current_sell_price]  NUMERIC(19,6) NULL,                       -- Preço de venda recebido
        [supplyer]            NUMERIC(10,0) NULL,                       -- Identificador de fornecedor recebido
        [minimum_stock]       NUMERIC(13,3) NULL,                       -- Stock mínimo recebido
        [category]            INT NULL,                                 -- Código de categoria recebido
        [classification]      VARCHAR(20) NULL,                         -- Classificação recebida
        [last_cost_price]     NUMERIC(19,6) NULL,                       -- Último preço de custo recebido
        [vat_rate]            NUMERIC(2,0) NULL,                        -- Taxa de IVA recebida
        [create_date]         DATE NULL,                                -- Data de criação na fonte
        [create_time]         TIME(7) NULL,                             -- Hora de criação na fonte
        [last_update_date]    DATE NULL,                                -- Data da última alteração na fonte
        [last_update_time]    TIME(7) NULL,                             -- Hora da última alteração na fonte
        [error_code]          VARCHAR(20) NOT NULL,                     -- Código da anomalia (ex.: PRD_NULL_ATTR, PRD_FK_INVALID)
        [error_description]   VARCHAR(255) NULL,                        -- Descrição do problema de qualidade que impediu a carga
        [rejected_at]         DATETIME NOT NULL CONSTRAINT [DF_err_products_rejected_at] DEFAULT (GETDATE()),  -- Data e hora em que o registo foi rejeitado
        CONSTRAINT [PK_err_products] PRIMARY KEY CLUSTERED ([error_id])
    );
