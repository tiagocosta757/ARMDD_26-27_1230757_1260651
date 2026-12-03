-- Dim_Currency: dimensão (secção 3.4 do relatório)
-- Inclui o membro por omissão com chave 0 (secção 3.4).
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.Dim_Currency', N'U') IS NULL
    CREATE TABLE [dbo].[Dim_Currency]
    (
        [currency_key]     INT IDENTITY(1,1) NOT NULL,                  -- Chave surrogate
        [currency_code]    VARCHAR(10) NOT NULL,                        -- Código ISO da moeda
        [currency_name]    VARCHAR(50) NOT NULL,                        -- Designação da moeda
        [currency_symbol]  VARCHAR(10) NOT NULL,                        -- Símbolo monetário
        CONSTRAINT [PK_Dim_Currency] PRIMARY KEY CLUSTERED ([currency_key])
    );

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Dim_Currency_currency_code')
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Dim_Currency_currency_code] ON [dbo].[Dim_Currency] ([currency_code]);

-- Membro por omissão (chave 0)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dim_Currency] WHERE [currency_key] = 0)
BEGIN
    SET IDENTITY_INSERT [dbo].[Dim_Currency] ON;
    INSERT INTO [dbo].[Dim_Currency] ([currency_key], [currency_code], [currency_name], [currency_symbol])
    VALUES (0, 'N/D', N'Não definido', N'N/D');
    SET IDENTITY_INSERT [dbo].[Dim_Currency] OFF;
END;
