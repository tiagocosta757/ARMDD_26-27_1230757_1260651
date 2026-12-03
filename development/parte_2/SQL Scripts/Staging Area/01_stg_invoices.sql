-- stg_invoices: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_invoices', N'U') IS NULL
    CREATE TABLE [dbo].[stg_invoices]
    (
        [invoice_stamp_id]  CHAR(25) NOT NULL,                          -- Identificador único da fatura na fonte
        [invoice_date]      DATE NULL,                                  -- Data de emissão da fatura
        [customer]          NUMERIC(10,0) NULL,                         -- Número do cliente associado à fatura
        [employee]          NUMERIC(6,0) NULL,                          -- Número do empregado que emitiu a fatura
        [payment_date]      DATE NULL,                                  -- Data de pagamento da fatura
        [currency]          VARCHAR(11) NULL,                           -- Designação da moeda registada na fatura
        [products_total]    NUMERIC(19,6) NULL,                         -- Valor total líquido dos produtos da fatura
        [shipping_cost]     NUMERIC(19,6) NULL,                         -- Custo de expedição ao nível da fatura
        [total_for_vat]     NUMERIC(19,6) NULL,                         -- Valor base registado para efeitos de IVA
        [vat_value]         NUMERIC(19,6) NULL,                         -- Valor total de IVA da fatura
        [final_total]       NUMERIC(19,6) NULL,                         -- Valor total da fatura com IVA e expedição
        [create_date]       DATE NULL,                                  -- Data de criação do registo na fonte
        [create_time]       TIME(7) NULL,                               -- Hora de criação do registo na fonte
        [last_update_date]  DATE NULL,                                  -- Data da última alteração do registo na fonte
        [last_update_time]  TIME(7) NULL,                               -- Hora da última alteração do registo na fonte
        [extracted_at]      DATETIME NOT NULL CONSTRAINT [DF_stg_invoices_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_invoices] PRIMARY KEY CLUSTERED ([invoice_stamp_id])
    );
