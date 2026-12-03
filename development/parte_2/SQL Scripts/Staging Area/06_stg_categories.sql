-- stg_categories: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_categories', N'U') IS NULL
    CREATE TABLE [dbo].[stg_categories]
    (
        [Code]          INT NOT NULL,                                   -- Código da categoria
        [Category]      VARCHAR(35) NULL,                               -- Designação da categoria
        [extracted_at]  DATETIME NOT NULL CONSTRAINT [DF_stg_categories_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_categories] PRIMARY KEY CLUSTERED ([Code])
    );
