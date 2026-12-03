-- Dim_Customer: dimensão (secção 3.4 do relatório)
-- Inclui o membro por omissão com chave 0 (secção 3.4).
-- Atributos de SCD: row_expiration_date fica a NULL na versão em vigor.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.Dim_Customer', N'U') IS NULL
    CREATE TABLE [dbo].[Dim_Customer]
    (
        [customer_key]         INT IDENTITY(1,1) NOT NULL,              -- Chave surrogate
        [customer_number]      INT NOT NULL,                            -- Identificador do cliente na fonte
        [customer_name]        VARCHAR(100) NOT NULL,                   -- Nome do cliente. Análise 4
        [customer_type]        VARCHAR(30) NOT NULL,                    -- Tipo de cliente. Análise 7
        [customer_segment]     VARCHAR(20) NOT NULL,                    -- Segmento comercial do cliente
        [taxpayer_number]      VARCHAR(20) NOT NULL,                    -- Número de contribuinte
        [address]              VARCHAR(150) NOT NULL,                   -- Morada
        [locality]             VARCHAR(50) NOT NULL,                    -- Localidade
        [postal_code]          VARCHAR(10) NOT NULL,                    -- Código postal
        [city]                 VARCHAR(50) NOT NULL,                    -- Cidade, extraída da designação postal. Análises 2 e 8
        [zone_code]            INT NOT NULL,                            -- Código da zona
        [zone_name]            VARCHAR(50) NOT NULL,                    -- Designação da zona. Análises 1, 9 e 10
        [assigned_seller]      VARCHAR(100) NOT NULL,                   -- Vendedor atribuído ao cliente
        [payment_days]         INT NOT NULL,                            -- Prazo de pagamento acordado
        [row_effective_date]   DATE NOT NULL,                           -- Início de validade do registo
        [row_expiration_date]  DATE NULL,                               -- Fim de validade do registo
        [is_current]           BIT NOT NULL,                            -- Indica o registo em vigor
        CONSTRAINT [PK_Dim_Customer] PRIMARY KEY CLUSTERED ([customer_key])
    );

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Dim_Customer_customer_number')
    CREATE NONCLUSTERED INDEX [IX_Dim_Customer_customer_number] ON [dbo].[Dim_Customer] ([customer_number], [is_current]);

-- Membro por omissão (chave 0)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dim_Customer] WHERE [customer_key] = 0)
BEGIN
    SET IDENTITY_INSERT [dbo].[Dim_Customer] ON;
    INSERT INTO [dbo].[Dim_Customer] ([customer_key], [customer_number], [customer_name], [customer_type], [customer_segment], [taxpayer_number], [address], [locality], [postal_code], [city], [zone_code], [zone_name], [assigned_seller], [payment_days], [row_effective_date], [row_expiration_date], [is_current])
    VALUES (0, 0, N'Não definido', N'Não definido', N'Não definido', N'Não definido', N'Não definido', N'Não definido', N'N/D', N'Não definido', 0, N'Não definido', N'Não definido', 0, '19000101', NULL, 1);
    SET IDENTITY_INSERT [dbo].[Dim_Customer] OFF;
END;
