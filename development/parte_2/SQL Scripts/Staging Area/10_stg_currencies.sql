-- stg_currencies: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_currencies', N'U') IS NULL
    CREATE TABLE [dbo].[stg_currencies]
    (
        [currency_code]    VARCHAR(10) NOT NULL,                        -- Código ISO da moeda (ex.: EUR, GBP)
        [currency_name]    VARCHAR(50) NULL,                            -- Designação da moeda
        [currency_symbol]  VARCHAR(10) NULL,                            -- Símbolo monetário
        [extracted_at]     DATETIME NOT NULL CONSTRAINT [DF_stg_currencies_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de carregamento na staging area
        CONSTRAINT [PK_stg_currencies] PRIMARY KEY CLUSTERED ([currency_code])
    );
