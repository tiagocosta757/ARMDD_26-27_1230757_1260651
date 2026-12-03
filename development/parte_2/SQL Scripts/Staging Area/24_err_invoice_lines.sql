-- err_invoice_lines: Tabela de rejeição (secção 5.3)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.err_invoice_lines', N'U') IS NULL
    CREATE TABLE [dbo].[err_invoice_lines]
    (
        [error_id]               INT IDENTITY(1,1) NOT NULL,            -- Identificador sequencial do registo de rejeição
        [invoice_line_stamp_id]  CHAR(25) NULL,                         -- Identificador da linha de fatura na fonte
        [invoice_stamp_id]       CHAR(25) NULL,                         -- Identificador da fatura recebido
        [product]                CHAR(18) NULL,                         -- Referência do produto recebida
        [quantity]               NUMERIC(14,4) NULL,                    -- Quantidade recebida
        [unit_price]             NUMERIC(19,6) NULL,                    -- Preço unitário recebido
        [line_total]             NUMERIC(19,6) NULL,                    -- Valor líquido da linha recebido
        [line_vat]               NUMERIC(19,6) NULL,                    -- Valor de IVA da linha recebido
        [create_date]            DATE NULL,                             -- Data de criação na fonte
        [create_time]            TIME(7) NULL,                          -- Hora de criação na fonte
        [last_update_date]       DATE NULL,                             -- Data da última alteração na fonte
        [last_update_time]       TIME(7) NULL,                          -- Hora da última alteração na fonte
        [error_code]             VARCHAR(20) NOT NULL,                  -- Código da anomalia (ex.: LIN_FK_PROD, LIN_FK_INV, LIN_INVALID_VAL)
        [error_description]      VARCHAR(255) NULL,                     -- Descrição do problema de qualidade que impediu a carga
        [rejected_at]            DATETIME NOT NULL CONSTRAINT [DF_err_invoice_lines_rejected_at] DEFAULT (GETDATE()),  -- Data e hora em que o registo foi rejeitado
        CONSTRAINT [PK_err_invoice_lines] PRIMARY KEY CLUSTERED ([error_id])
    );
