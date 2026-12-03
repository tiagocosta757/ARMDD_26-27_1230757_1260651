-- stg_exchange_rates: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_exchange_rates', N'U') IS NULL
    CREATE TABLE [dbo].[stg_exchange_rates]
    (
        [rate_date]                  DATE NOT NULL,                     -- Data de referência da taxa de câmbio
        [source_currency_code]       VARCHAR(10) NOT NULL,              -- Código ISO da moeda de origem
        [destination_currency_code]  VARCHAR(10) NOT NULL,              -- Código ISO da moeda de destino
        [exchange_rate]              DECIMAL(12,6) NULL,                -- Unidades da moeda de destino por uma unidade da moeda de origem
        [extracted_at]               DATETIME NOT NULL CONSTRAINT [DF_stg_exchange_rates_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de carregamento na staging area
        CONSTRAINT [PK_stg_exchange_rates] PRIMARY KEY CLUSTERED ([rate_date], [source_currency_code], [destination_currency_code])
    );
