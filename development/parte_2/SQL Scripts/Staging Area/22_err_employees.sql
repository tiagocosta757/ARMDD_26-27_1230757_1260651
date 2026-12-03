-- err_employees: Tabela de rejeição (secção 5.3)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.err_employees', N'U') IS NULL
    CREATE TABLE [dbo].[err_employees]
    (
        [error_id]           INT IDENTITY(1,1) NOT NULL,                -- Identificador sequencial do registo de rejeição
        [number]             NUMERIC(6,0) NULL,                         -- Identificador do empregado na fonte
        [code]               VARCHAR(20) NULL,                          -- Código do empregado recebido
        [name]               VARCHAR(30) NULL,                          -- Nome do empregado recebido
        [group]              VARCHAR(20) NULL,                          -- Função recebida
        [departament]        VARCHAR(20) NULL,                          -- Departamento recebido
        [email]              VARCHAR(100) NULL,                         -- Correio eletrónico recebido
        [chief]              NUMERIC(6,0) NULL,                         -- Número do responsável hierárquico recebido
        [create_date]        DATE NULL,                                 -- Data de criação na fonte
        [create_time]        TIME(7) NULL,                              -- Hora de criação na fonte
        [last_update_date]   DATE NULL,                                 -- Data da última alteração na fonte
        [last_update_time]   TIME(7) NULL,                              -- Hora da última alteração na fonte
        [error_code]         VARCHAR(20) NOT NULL,                      -- Código da anomalia (ex.: EMP_NO_NAME, EMP_FK_CHIEF)
        [error_description]  VARCHAR(255) NULL,                         -- Descrição do problema de qualidade que impediu a carga
        [rejected_at]        DATETIME NOT NULL CONSTRAINT [DF_err_employees_rejected_at] DEFAULT (GETDATE()),  -- Data e hora em que o registo foi rejeitado
        CONSTRAINT [PK_err_employees] PRIMARY KEY CLUSTERED ([error_id])
    );
