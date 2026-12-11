-- stg_clean_invoices: faturas do lote que passaram a validação do package Load Fact_Sales.
-- Tabela de trabalho, limpa no início de cada execução. Guarda o cliente canónico, a moeda em
-- código ISO, o frete já recuperado e a taxa de câmbio para Euro da data da fatura, que são usados
-- na limpeza das linhas.
IF OBJECT_ID(N'dbo.stg_clean_invoices', N'U') IS NULL
    CREATE TABLE [dbo].[stg_clean_invoices]
    (
        [invoice_stamp_id]  CHAR(25) NOT NULL,                          -- Identificador da fatura na fonte
        [invoice_date]      DATE NOT NULL,                              -- Data de emissão da fatura
        [customer_number]   INT NOT NULL,                               -- Identificador canónico do cliente (via stg_customer_map)
        [employee_number]   INT NOT NULL,                               -- Identificador do empregado
        [currency_code]     VARCHAR(10) NOT NULL,                       -- Código ISO da moeda da fatura
        [freight]           DECIMAL(19,6) NOT NULL,                     -- Custo de expedição da fatura, recuperado quando diverge
        [exchange_rate]     DECIMAL(12,6) NOT NULL,                     -- Taxa de câmbio para Euro na data da fatura
        CONSTRAINT [PK_stg_clean_invoices] PRIMARY KEY CLUSTERED ([invoice_stamp_id])
    );