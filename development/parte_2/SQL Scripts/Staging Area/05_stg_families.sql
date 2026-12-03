-- stg_families: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_families', N'U') IS NULL
    CREATE TABLE [dbo].[stg_families]
    (
        [reference]         VARCHAR(18) NOT NULL,                       -- Código da família
        [name]              VARCHAR(60) NULL,                           -- Designação da família
        [classification]    VARCHAR(20) NULL,                           -- Classificação associada à família
        [create_date]       DATE NULL,                                  -- Data de criação do registo na fonte
        [create_time]       TIME(7) NULL,                               -- Hora de criação do registo na fonte
        [last_update_date]  DATE NULL,                                  -- Data da última alteração do registo na fonte
        [last_update_time]  TIME(7) NULL,                               -- Hora da última alteração do registo na fonte
        [extracted_at]      DATETIME NOT NULL CONSTRAINT [DF_stg_families_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_families] PRIMARY KEY CLUSTERED ([reference])
    );
