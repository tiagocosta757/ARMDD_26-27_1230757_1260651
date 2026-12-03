-- stg_employees: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_employees', N'U') IS NULL
    CREATE TABLE [dbo].[stg_employees]
    (
        [number]            NUMERIC(6,0) NOT NULL,                      -- Identificador do empregado na fonte
        [code]              VARCHAR(20) NULL,                           -- Código do empregado
        [name]              VARCHAR(30) NULL,                           -- Nome do empregado
        [group]             VARCHAR(20) NULL,                           -- Função desempenhada
        [departament]       VARCHAR(20) NULL,                           -- Departamento registado na fonte
        [email]             VARCHAR(100) NULL,                          -- Endereço de correio eletrónico
        [chief]             NUMERIC(6,0) NULL,                          -- Número do responsável hierárquico
        [create_date]       DATE NULL,                                  -- Data de criação do registo na fonte
        [create_time]       TIME(7) NULL,                               -- Hora de criação do registo na fonte
        [last_update_date]  DATE NULL,                                  -- Data da última alteração do registo na fonte
        [last_update_time]  TIME(7) NULL,                               -- Hora da última alteração do registo na fonte
        [extracted_at]      DATETIME NOT NULL CONSTRAINT [DF_stg_employees_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_employees] PRIMARY KEY CLUSTERED ([number])
    );
