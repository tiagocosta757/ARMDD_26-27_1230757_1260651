-- stg_customer_map: Tabela de consolidação de clientes duplicados (secções 5.2 e 6.2.1)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_customer_map', N'U') IS NULL
    CREATE TABLE [dbo].[stg_customer_map]
    (
        [original_customer_number]   INT NOT NULL,                      -- Identificador do cliente no sistema operacional
        [canonical_customer_number]  INT NULL,                          -- Identificador único consolidado atribuído ao cliente
        [is_duplicate]               BIT NULL,                          -- Indica se o registo original foi fundido noutro identificador
        [match_type]                 VARCHAR(20) NULL,                  -- Critério de agregação (Único, Contribuinte igual, Morada e código postal iguais)
        CONSTRAINT [PK_stg_customer_map] PRIMARY KEY CLUSTERED ([original_customer_number])
    );
