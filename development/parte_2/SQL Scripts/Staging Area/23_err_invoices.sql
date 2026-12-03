-- err_invoices: Tabela de rejeição (secção 5.3)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.err_invoices', N'U') IS NULL
    CREATE TABLE [dbo].[err_invoices]
    (
        [error_id]           INT IDENTITY(1,1) NOT NULL,                -- Identificador sequencial do registo de rejeição
        [invoice_stamp_id]   CHAR(25) NULL,                             -- Identificador da fatura na fonte
        [invoice_date]       DATE NULL,                                 -- Data de emissão recebida
        [customer]           NUMERIC(10,0) NULL,                        -- Número do cliente recebido
        [employee]           NUMERIC(6,0) NULL,                         -- Número do empregado recebido
        [payment_date]       DATE NULL,                                 -- Data de pagamento recebida
        [currency]           VARCHAR(11) NULL,                          -- Moeda recebida
        [products_total]     NUMERIC(19,6) NULL,                        -- Total de produtos recebido
        [shipping_cost]      NUMERIC(19,6) NULL,                        -- Custo de expedição recebido
        [total_for_vat]      NUMERIC(19,6) NULL,                        -- Base de IVA recebida
        [vat_value]          NUMERIC(19,6) NULL,                        -- Valor de IVA recebido
        [final_total]        NUMERIC(19,6) NULL,                        -- Total da fatura recebido
        [create_date]        DATE NULL,                                 -- Data de criação na fonte
        [create_time]        TIME(7) NULL,                              -- Hora de criação na fonte
        [last_update_date]   DATE NULL,                                 -- Data da última alteração na fonte
        [last_update_time]   TIME(7) NULL,                              -- Hora da última alteração na fonte
        [error_code]         VARCHAR(20) NOT NULL,                      -- Código da anomalia (ex.: INV_FK_CUST, INV_FK_EMP, INV_NO_RATE)
        [error_description]  VARCHAR(255) NULL,                         -- Descrição do problema de qualidade que impediu a carga
        [rejected_at]        DATETIME NOT NULL CONSTRAINT [DF_err_invoices_rejected_at] DEFAULT (GETDATE()),  -- Data e hora em que o registo foi rejeitado
        CONSTRAINT [PK_err_invoices] PRIMARY KEY CLUSTERED ([error_id])
    );
