-- Fact_Sales: tabela de factos (secção 3.4 do relatório)
-- Chave primária: date_key, customer_key, product_key, employee_key (sem identificadores do sistema operacional).
-- Índice não agrupado em cada chave estrangeira que não lidera a chave primária.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.Fact_Sales', N'U') IS NULL
    CREATE TABLE [dbo].[Fact_Sales]
    (
        [date_key]               INT NOT NULL,                          -- Referência a Dim_Date
        [product_key]            INT NOT NULL,                          -- Referência a Dim_Product
        [customer_key]           INT NOT NULL,                          -- Referência a Dim_Customer
        [supplier_key]           INT NOT NULL,                          -- Referência a Dim_Supplier
        [employee_key]           INT NOT NULL,                          -- Referência a Dim_Employee
        [currency_key]           INT NOT NULL,                          -- Referência a Dim_Currency
        [invoice_stamp_id]       VARCHAR(50) NOT NULL,                  -- Identificador da fatura
        [quantity]               INT NOT NULL,                          -- Quantidade vendida. Análises 3, 7 e 10
        [unit_price]             DECIMAL(12,2) NOT NULL,                -- Preço unitário praticado
        [value_without_vat]      DECIMAL(12,2) NOT NULL,                -- Valor da linha sem IVA
        [vat_amount]             DECIMAL(12,2) NOT NULL,                -- Valor do IVA da linha
        [value_with_vat]         DECIMAL(12,2) NOT NULL,                -- Valor da linha com IVA
        [allocated_freight]      DECIMAL(12,3) NOT NULL,                -- Frete alocado à linha em partes iguais. Análise 2
        [value_without_vat_eur]  DECIMAL(12,2) NOT NULL,                -- Valor sem IVA em Euro. Análises 4 e 9
        [vat_amount_eur]         DECIMAL(12,2) NOT NULL,                -- Valor do IVA em Euro. Análises 4 e 8
        [value_with_vat_eur]     DECIMAL(12,2) NOT NULL,                -- Valor com IVA em Euro. Análises 1, 5, 6 e 10
        [allocated_freight_eur]  DECIMAL(12,3) NOT NULL,                -- Frete alocado em Euro
        CONSTRAINT [PK_Fact_Sales] PRIMARY KEY CLUSTERED ([date_key], [customer_key], [product_key], [employee_key])
    );

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Sales_date')
    ALTER TABLE [dbo].[Fact_Sales] ADD CONSTRAINT [FK_Fact_Sales_date] FOREIGN KEY ([date_key]) REFERENCES [dbo].[Dim_Date] ([date_key]);

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Sales_product')
    ALTER TABLE [dbo].[Fact_Sales] ADD CONSTRAINT [FK_Fact_Sales_product] FOREIGN KEY ([product_key]) REFERENCES [dbo].[Dim_Product] ([product_key]);

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Sales_customer')
    ALTER TABLE [dbo].[Fact_Sales] ADD CONSTRAINT [FK_Fact_Sales_customer] FOREIGN KEY ([customer_key]) REFERENCES [dbo].[Dim_Customer] ([customer_key]);

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Sales_supplier')
    ALTER TABLE [dbo].[Fact_Sales] ADD CONSTRAINT [FK_Fact_Sales_supplier] FOREIGN KEY ([supplier_key]) REFERENCES [dbo].[Dim_Supplier] ([supplier_key]);

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Sales_employee')
    ALTER TABLE [dbo].[Fact_Sales] ADD CONSTRAINT [FK_Fact_Sales_employee] FOREIGN KEY ([employee_key]) REFERENCES [dbo].[Dim_Employee] ([employee_key]);

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Fact_Sales_currency')
    ALTER TABLE [dbo].[Fact_Sales] ADD CONSTRAINT [FK_Fact_Sales_currency] FOREIGN KEY ([currency_key]) REFERENCES [dbo].[Dim_Currency] ([currency_key]);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Fact_Sales_product_key')
    CREATE NONCLUSTERED INDEX [IX_Fact_Sales_product_key] ON [dbo].[Fact_Sales] ([product_key]);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Fact_Sales_customer_key')
    CREATE NONCLUSTERED INDEX [IX_Fact_Sales_customer_key] ON [dbo].[Fact_Sales] ([customer_key]);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Fact_Sales_supplier_key')
    CREATE NONCLUSTERED INDEX [IX_Fact_Sales_supplier_key] ON [dbo].[Fact_Sales] ([supplier_key]);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Fact_Sales_employee_key')
    CREATE NONCLUSTERED INDEX [IX_Fact_Sales_employee_key] ON [dbo].[Fact_Sales] ([employee_key]);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Fact_Sales_currency_key')
    CREATE NONCLUSTERED INDEX [IX_Fact_Sales_currency_key] ON [dbo].[Fact_Sales] ([currency_key]);
