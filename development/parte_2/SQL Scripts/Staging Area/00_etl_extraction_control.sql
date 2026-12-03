-- Tabela de controlo da extração incremental
-- Guarda, por tabela de origem, a marca temporal mais recente já extraída do sistema operacional.
-- Cada package de extração lê este valor, seleciona os registos com data/hora de criação ou de
-- alteração igual ou posterior e, no fim, atualiza-o com o máximo extraído.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.etl_extraction_control', N'U') IS NULL
    CREATE TABLE [dbo].[etl_extraction_control]
    (
        [source_table]           VARCHAR(50)  NOT NULL,                         -- Tabela do sistema operacional
        [last_source_timestamp]  DATETIME2(7) NOT NULL
            CONSTRAINT [DF_etl_extraction_control_ts] DEFAULT ('19000101'),     -- Maior data/hora (criação ou alteração) já extraída
        [last_run_at]            DATETIME     NULL,                             -- Data e hora da última extração concluída
        CONSTRAINT [PK_etl_extraction_control] PRIMARY KEY CLUSTERED ([source_table])
    );

INSERT INTO [dbo].[etl_extraction_control] ([source_table])
SELECT s.[source_table]
FROM (VALUES ('invoices'), ('invoices_lines'), ('customers'), ('products'),
             ('families'), ('suplliers'), ('employees')) AS s ([source_table])
WHERE NOT EXISTS (SELECT 1 FROM [dbo].[etl_extraction_control] c WHERE c.[source_table] = s.[source_table]);
