-- Dim_Supplier: dimensão (secção 3.4 do relatório)
-- Inclui o membro por omissão com chave 0 (secção 3.4).
-- Atributos de SCD: row_expiration_date fica a NULL na versão em vigor.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.Dim_Supplier', N'U') IS NULL
    CREATE TABLE [dbo].[Dim_Supplier]
    (
        [supplier_key]         INT IDENTITY(1,1) NOT NULL,              -- Chave surrogate
        [supplier_number]      INT NOT NULL,                            -- Identificador do fornecedor na fonte
        [supplier_name]        VARCHAR(100) NOT NULL,                   -- Nome do fornecedor. Análises 3 e 10
        [supplier_type]        VARCHAR(30) NOT NULL,                    -- Tipo de fornecedor
        [taxpayer_number]      VARCHAR(20) NOT NULL,                    -- Número de contribuinte
        [address]              VARCHAR(150) NOT NULL,                   -- Morada
        [city]                 VARCHAR(50) NOT NULL,                    -- Cidade
        [postal_code]          VARCHAR(10) NOT NULL,                    -- Código postal
        [zone_code]            INT NOT NULL,                            -- Código da zona
        [zone_name]            VARCHAR(50) NOT NULL,                    -- Designação da zona. Análise 10
        [nationality]          VARCHAR(50) NOT NULL,                    -- Nacionalidade
        [payment_days]         INT NOT NULL,                            -- Prazo de pagamento acordado
        [row_effective_date]   DATE NOT NULL,                           -- Início de validade do registo
        [row_expiration_date]  DATE NULL,                               -- Fim de validade do registo
        [is_current]           BIT NOT NULL,                            -- Indica o registo em vigor
        CONSTRAINT [PK_Dim_Supplier] PRIMARY KEY CLUSTERED ([supplier_key])
    );

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Dim_Supplier_supplier_number')
    CREATE NONCLUSTERED INDEX [IX_Dim_Supplier_supplier_number] ON [dbo].[Dim_Supplier] ([supplier_number], [is_current]);

-- Membro por omissão (chave 0)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dim_Supplier] WHERE [supplier_key] = 0)
BEGIN
    SET IDENTITY_INSERT [dbo].[Dim_Supplier] ON;
    INSERT INTO [dbo].[Dim_Supplier] ([supplier_key], [supplier_number], [supplier_name], [supplier_type], [taxpayer_number], [address], [city], [postal_code], [zone_code], [zone_name], [nationality], [payment_days], [row_effective_date], [row_expiration_date], [is_current])
    VALUES (0, 0, N'Não definido', N'Não definido', N'Não definido', N'Não definido', N'Não definido', N'N/D', 0, N'Não definido', N'Não definido', 0, '19000101', NULL, 1);
    SET IDENTITY_INSERT [dbo].[Dim_Supplier] OFF;
END;
