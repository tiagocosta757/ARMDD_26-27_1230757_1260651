-- stg_clean_sales: Tabela de transformação e consolidação (secção 5.2)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_clean_sales', N'U') IS NULL
    CREATE TABLE [dbo].[stg_clean_sales]
    (
        [invoice_line_stamp_id]  VARCHAR(50) NOT NULL,                  -- Identificador da linha de fatura na fonte, usado no controlo de carregamento
        [invoice_stamp_id]       VARCHAR(50) NULL,                      -- Identificador da fatura
        [invoice_date]           DATE NULL,                             -- Data de emissão da fatura
        [product_reference]      VARCHAR(20) NULL,                      -- Referência do produto vendido
        [customer_number]        INT NULL,                              -- Identificador canónico do cliente (via stg_customer_map)
        [supplier_number]        INT NULL,                              -- Identificador do fornecedor do produto vendido
        [employee_number]        INT NULL,                              -- Identificador do empregado que efetuou a venda
        [currency_code]          VARCHAR(10) NULL,                      -- Código ISO da moeda da fatura
        [quantity]               INT NULL,                              -- Quantidade vendida
        [unit_price]             DECIMAL(12,2) NULL,                    -- Preço unitário praticado na moeda original
        [value_without_vat]      DECIMAL(12,2) NULL,                    -- Valor da linha sem IVA na moeda original
        [vat_amount]             DECIMAL(12,2) NULL,                    -- Valor do IVA da linha na moeda original
        [value_with_vat]         DECIMAL(12,2) NULL,                    -- Valor da linha com IVA na moeda original
        [allocated_freight]      DECIMAL(12,3) NULL,                    -- Frete alocado à linha em partes iguais, na moeda original
        [exchange_rate]          DECIMAL(12,6) NULL,                    -- Taxa de câmbio usada no cálculo dos valores em Euro. Não é carregada em Fact_Sales
        [value_without_vat_eur]  DECIMAL(12,2) NULL,                    -- Valor da linha sem IVA convertido para Euro
        [vat_amount_eur]         DECIMAL(12,2) NULL,                    -- Valor do IVA da linha convertido para Euro
        [value_with_vat_eur]     DECIMAL(12,2) NULL,                    -- Valor da linha com IVA convertido para Euro
        [allocated_freight_eur]  DECIMAL(12,3) NULL,                    -- Frete alocado convertido para Euro
        [load_status]            VARCHAR(20) NOT NULL CONSTRAINT [DF_stg_clean_sales_load_status] DEFAULT ('Pendente'),  -- Estado do carregamento da linha (Pendente, Carregada, Rejeitada)
        [loaded_at]              DATETIME NULL,                         -- Data e hora de carregamento em Fact_Sales
        CONSTRAINT [PK_stg_clean_sales] PRIMARY KEY CLUSTERED ([invoice_line_stamp_id])
    );
