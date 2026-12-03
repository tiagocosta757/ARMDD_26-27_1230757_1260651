-- stg_zones: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_zones', N'U') IS NULL
    CREATE TABLE [dbo].[stg_zones]
    (
        [code]          NUMERIC(5,0) NOT NULL,                          -- Código da zona geográfica
        [zone]          VARCHAR(50) NULL,                               -- Designação da zona geográfica
        [extracted_at]  DATETIME NOT NULL CONSTRAINT [DF_stg_zones_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_zones] PRIMARY KEY CLUSTERED ([code])
    );
