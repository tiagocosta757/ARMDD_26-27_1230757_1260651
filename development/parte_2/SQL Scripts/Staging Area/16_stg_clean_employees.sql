-- stg_clean_employees: Tabela de transformação e consolidação (secção 5.2)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_clean_employees', N'U') IS NULL
    CREATE TABLE [dbo].[stg_clean_employees]
    (
        [employee_number]     INT NOT NULL,                             -- Identificador do empregado na fonte
        [employee_code]       VARCHAR(20) NULL,                         -- Código do empregado
        [employee_name]       VARCHAR(100) NULL,                        -- Nome do empregado
        [employee_group]      VARCHAR(50) NULL,                         -- Função desempenhada
        [department]          VARCHAR(50) NULL,                         -- Departamento obtido do campo departament
        [chief_number]        INT NULL,                                 -- Número do responsável hierárquico (NULL nos responsáveis de topo)
        [chief_name]          VARCHAR(100) NULL,                        -- Nome do responsável hierárquico resolvido por auto-junção (Não aplicável nos responsáveis de topo)
        [source_update_date]  DATE NULL,                                -- Data de referência da alteração para controlo de SCD
        CONSTRAINT [PK_stg_clean_employees] PRIMARY KEY CLUSTERED ([employee_number])
    );
