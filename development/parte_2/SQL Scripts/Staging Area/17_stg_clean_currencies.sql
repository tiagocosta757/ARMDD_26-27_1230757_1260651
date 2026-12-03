-- stg_clean_currencies: Tabela de transformação e consolidação (secção 5.2)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_clean_currencies', N'U') IS NULL
    CREATE TABLE [dbo].[stg_clean_currencies]
    (
        [currency_code]    VARCHAR(10) NOT NULL,                        -- Código ISO da moeda (ex.: EUR, GBP)
        [currency_name]    VARCHAR(50) NULL,                            -- Designação da moeda
        [currency_symbol]  VARCHAR(10) NULL,                            -- Símbolo monetário
        CONSTRAINT [PK_stg_clean_currencies] PRIMARY KEY CLUSTERED ([currency_code])
    );
