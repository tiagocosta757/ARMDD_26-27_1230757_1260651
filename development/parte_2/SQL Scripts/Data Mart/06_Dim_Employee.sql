-- Dim_Employee: dimensão (secção 3.4 do relatório)
-- Inclui o membro por omissão com chave 0 (secção 3.4).
-- Atributos de SCD: row_expiration_date fica a NULL na versão em vigor.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.Dim_Employee', N'U') IS NULL
    CREATE TABLE [dbo].[Dim_Employee]
    (
        [employee_key]         INT IDENTITY(1,1) NOT NULL,              -- Chave surrogate
        [employee_number]      INT NOT NULL,                            -- Identificador do empregado na fonte
        [employee_code]        VARCHAR(20) NOT NULL,                    -- Código do empregado
        [employee_name]        VARCHAR(100) NOT NULL,                   -- Nome do empregado. Análises 3 e 4
        [employee_group]       VARCHAR(50) NOT NULL,                    -- Função desempenhada
        [department]           VARCHAR(50) NOT NULL,                    -- Departamento
        [chief_number]         INT NULL,                                -- Número do responsável hierárquico (NULL nos responsáveis de topo)
        [chief_name]           VARCHAR(100) NOT NULL,                   -- Nome do responsável hierárquico (Não aplicável nos responsáveis de topo)
        [row_effective_date]   DATE NOT NULL,                           -- Início de validade do registo
        [row_expiration_date]  DATE NULL,                               -- Fim de validade do registo
        [is_current]           BIT NOT NULL,                            -- Indica o registo em vigor
        CONSTRAINT [PK_Dim_Employee] PRIMARY KEY CLUSTERED ([employee_key])
    );

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Dim_Employee_employee_number')
    CREATE NONCLUSTERED INDEX [IX_Dim_Employee_employee_number] ON [dbo].[Dim_Employee] ([employee_number], [is_current]);

-- Membro por omissão (chave 0)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dim_Employee] WHERE [employee_key] = 0)
BEGIN
    SET IDENTITY_INSERT [dbo].[Dim_Employee] ON;
    INSERT INTO [dbo].[Dim_Employee] ([employee_key], [employee_number], [employee_code], [employee_name], [employee_group], [department], [chief_number], [chief_name], [row_effective_date], [row_expiration_date], [is_current])
    VALUES (0, 0, N'Não definido', N'Não definido', N'Não definido', N'Não definido', NULL, N'Não aplicável', '19000101', NULL, 1);
    SET IDENTITY_INSERT [dbo].[Dim_Employee] OFF;
END;
