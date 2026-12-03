-- Dim_Product: dimensão (secção 3.4 do relatório)
-- Inclui o membro por omissão com chave 0 (secção 3.4).
-- Atributos de SCD: row_expiration_date fica a NULL na versão em vigor.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.Dim_Product', N'U') IS NULL
    CREATE TABLE [dbo].[Dim_Product]
    (
        [product_key]             INT IDENTITY(1,1) NOT NULL,           -- Chave surrogate
        [product_reference]       VARCHAR(20) NOT NULL,                 -- Referência do produto
        [product_designation]     VARCHAR(150) NOT NULL,                -- Designação do produto
        [product_classification]  VARCHAR(50) NOT NULL,                 -- Classificação de topo do produto
        [family_reference]        VARCHAR(20) NOT NULL,                 -- Código da família
        [family_name]             VARCHAR(100) NOT NULL,                -- Designação da família. Análises 2, 6 e 10
        [family_classification]   VARCHAR(50) NOT NULL,                 -- Classificação associada à família
        [category_code]           INT NOT NULL,                         -- Código da categoria
        [category_name]           VARCHAR(50) NOT NULL,                 -- Designação da categoria. Análises 1, 5 e 9
        [vat_rate]                DECIMAL(5,2) NOT NULL,                -- Taxa de IVA aplicável ao produto
        [current_sell_price]      DECIMAL(12,2) NOT NULL,               -- Preço de venda em vigor
        [row_effective_date]      DATE NOT NULL,                        -- Início de validade do registo
        [row_expiration_date]     DATE NULL,                            -- Fim de validade do registo
        [is_current]              BIT NOT NULL,                         -- Indica o registo em vigor
        CONSTRAINT [PK_Dim_Product] PRIMARY KEY CLUSTERED ([product_key])
    );

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Dim_Product_product_reference')
    CREATE NONCLUSTERED INDEX [IX_Dim_Product_product_reference] ON [dbo].[Dim_Product] ([product_reference], [is_current]);

-- Membro por omissão (chave 0)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dim_Product] WHERE [product_key] = 0)
BEGIN
    SET IDENTITY_INSERT [dbo].[Dim_Product] ON;
    INSERT INTO [dbo].[Dim_Product] ([product_key], [product_reference], [product_designation], [product_classification], [family_reference], [family_name], [family_classification], [category_code], [category_name], [vat_rate], [current_sell_price], [row_effective_date], [row_expiration_date], [is_current])
    VALUES (0, N'Não definido', N'Não definido', N'Não definido', N'Não definido', N'Não definido', N'Não definido', 0, N'Não definido', 0, 0, '19000101', NULL, 1);
    SET IDENTITY_INSERT [dbo].[Dim_Product] OFF;
END;
