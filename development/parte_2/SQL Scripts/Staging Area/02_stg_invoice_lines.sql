-- stg_invoice_lines: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_invoice_lines', N'U') IS NULL
    CREATE TABLE [dbo].[stg_invoice_lines]
    (
        [invoice_line_stamp_id]  CHAR(25) NOT NULL,                     -- Identificador único da linha de fatura
        [invoice_stamp_id]       CHAR(25) NULL,                         -- Identificador da fatura a que pertence a linha
        [product]                CHAR(18) NULL,                         -- Referência do produto vendido
        [quantity]               NUMERIC(14,4) NULL,                    -- Quantidade vendida na linha
        [unit_price]             NUMERIC(19,6) NULL,                    -- Preço unitário praticado na linha
        [line_total]             NUMERIC(19,6) NULL,                    -- Valor líquido da linha sem IVA
        [line_vat]               NUMERIC(19,6) NULL,                    -- Valor do IVA da linha
        [create_date]            DATE NULL,                             -- Data de criação do registo na fonte
        [create_time]            TIME(7) NULL,                          -- Hora de criação do registo na fonte
        [last_update_date]       DATE NULL,                             -- Data da última alteração do registo na fonte
        [last_update_time]       TIME(7) NULL,                          -- Hora da última alteração do registo na fonte
        [extracted_at]           DATETIME NOT NULL CONSTRAINT [DF_stg_invoice_lines_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_invoice_lines] PRIMARY KEY CLUSTERED ([invoice_line_stamp_id])
    );
