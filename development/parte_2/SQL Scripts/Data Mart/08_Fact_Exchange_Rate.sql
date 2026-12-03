-- Fact_Exchange_Rate: tabela de factos (secção 3.4 do relatório)
-- Chave primária: date_key, source_currency_key, destination_currency_key (sem identificadores do sistema operacional).
-- Índice não agrupado em cada chave estrangeira que não lidera a chave primária.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.Fact_Exchange_Rate', N'U') IS NULL
    CREATE TABLE [dbo].[Fact_Exchange_Rate]
    (
        [date_key]                  INT NOT NULL,                       -- Referência a Dim_Date
        [source_currency_key]       INT NOT NULL,                       -- Moeda de origem. Referência a Dim_Currency
        [destination_currency_key]  INT NOT NULL,                       -- Moeda de destino. Referência a Dim_Currency
        [source_destination_rate]   DECIMAL(12,6) NOT NULL,             -- Unidades da moeda de destino por uma unidade da moeda de origem
        [destination_source_rate]   DECIMAL(12,6) NOT NULL,             -- Unidades da moeda de origem por uma unidade da moeda de destino
        CONSTRAINT [PK_Fact_Exchange_Rate] PRIMARY KEY CLUSTERED ([date_key], [source_currency_key], [destination_currency_key])
    );

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Exchange_Rate_date')
    ALTER TABLE [dbo].[Fact_Exchange_Rate] ADD CONSTRAINT [FK_Fact_Exchange_Rate_date] FOREIGN KEY ([date_key]) REFERENCES [dbo].[Dim_Date] ([date_key]);

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Exchange_Rate_source_currency')
    ALTER TABLE [dbo].[Fact_Exchange_Rate] ADD CONSTRAINT [FK_Fact_Exchange_Rate_source_currency] FOREIGN KEY ([source_currency_key]) REFERENCES [dbo].[Dim_Currency] ([currency_key]);

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Exchange_Rate_destination_currency')
    ALTER TABLE [dbo].[Fact_Exchange_Rate] ADD CONSTRAINT [FK_Fact_Exchange_Rate_destination_currency] FOREIGN KEY ([destination_currency_key]) REFERENCES [dbo].[Dim_Currency] ([currency_key]);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Fact_Exchange_Rate_source_currency_key')
    CREATE NONCLUSTERED INDEX [IX_Fact_Exchange_Rate_source_currency_key] ON [dbo].[Fact_Exchange_Rate] ([source_currency_key]);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Fact_Exchange_Rate_destination_currency_key')
    CREATE NONCLUSTERED INDEX [IX_Fact_Exchange_Rate_destination_currency_key] ON [dbo].[Fact_Exchange_Rate] ([destination_currency_key]);
