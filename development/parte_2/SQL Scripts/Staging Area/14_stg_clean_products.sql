-- stg_clean_products: Tabela de transformação e consolidação (secção 5.2)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_clean_products', N'U') IS NULL
    CREATE TABLE [dbo].[stg_clean_products]
    (
        [product_reference]       VARCHAR(20) NOT NULL,                 -- Referência do produto limpa de espaços excedentes
        [product_designation]     VARCHAR(150) NULL,                    -- Designação do produto limpa
        [family_reference]        VARCHAR(20) NULL,                     -- Código da família
        [family_name]             VARCHAR(100) NULL,                    -- Designação da família obtida de stg_families
        [category_code]           INT NULL,                             -- Código da categoria
        [category_name]           VARCHAR(50) NULL,                     -- Designação da categoria obtida de stg_categories
        [supplier_number]         INT NULL,                             -- Identificador do fornecedor associado ao produto
        [vat_rate]                DECIMAL(5,2) NULL,                    -- Taxa de IVA aplicável ao produto
        [current_sell_price]      DECIMAL(12,2) NULL,                   -- Preço de venda em vigor convertido à escala real
        [source_update_date]      DATE NULL,                            -- Data de referência da alteração para controlo de SCD
        [product_classification]  VARCHAR(50) NULL,                     -- Classificação de topo do produto
        [family_classification]   VARCHAR(50) NULL,                     -- Classificação associada à família
        CONSTRAINT [PK_stg_clean_products] PRIMARY KEY CLUSTERED ([product_reference])
    );
