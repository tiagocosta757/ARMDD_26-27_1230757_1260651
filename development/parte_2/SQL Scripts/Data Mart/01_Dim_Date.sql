-- Dim_Date: dimensão (secção 3.4 do relatório)
-- Inclui o membro por omissão com chave 0 (secção 3.4).
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.Dim_Date', N'U') IS NULL
    CREATE TABLE [dbo].[Dim_Date]
    (
        [date_key]           INT NOT NULL,                              -- Surrogate key no formato AAAAMMDD
        [full_date]          DATE NOT NULL,                             -- Data completa
        [day_number]         INT NOT NULL,                              -- Dia do mês
        [day_of_week]        VARCHAR(15) NOT NULL,                      -- Nome do dia da semana (Segunda-feira a Domingo)
        [day_number_week]    INT NOT NULL,                              -- Número do dia na semana
        [is_weekend]         BIT NOT NULL,                              -- Indica se é sábado ou domingo. Análise 10
        [is_holiday]         BIT NOT NULL,                              -- Indica se é feriado nacional. Análise 10
        [holiday_name]       VARCHAR(50) NOT NULL,                      -- Designação do feriado (Não aplicável nos restantes dias)
        [week_number]        INT NOT NULL,                              -- Número da semana no ano. Análise 6
        [month_number]       INT NOT NULL,                              -- Número do mês
        [month_name]         VARCHAR(10) NOT NULL,                      -- Nome do mês
        [quarter]            INT NOT NULL,                              -- Trimestre. Análises 9 e 10
        [four_month_period]  INT NOT NULL,                              -- Quadrimestre. Análise 7
        [semester]           INT NOT NULL,                              -- Semestre. Análise 1
        [year]               INT NOT NULL,                              -- Ano
        [season]             VARCHAR(10) NOT NULL,                      -- Estação do ano. Análise 8
        [is_last_day_month]  BIT NOT NULL,                              -- Indica se é o último dia do mês. Análise 5
        CONSTRAINT [PK_Dim_Date] PRIMARY KEY CLUSTERED ([date_key])
    );

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Dim_Date_full_date')
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Dim_Date_full_date] ON [dbo].[Dim_Date] ([full_date]);

-- Membro por omissão (chave 0)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dim_Date] WHERE [date_key] = 0)
BEGIN
    INSERT INTO [dbo].[Dim_Date] ([date_key], [full_date], [day_number], [day_of_week], [day_number_week], [is_weekend], [is_holiday], [holiday_name], [week_number], [month_number], [month_name], [quarter], [four_month_period], [semester], [year], [season], [is_last_day_month])
    VALUES (0, '19000101', 0, N'Não definido', 0, 0, 0, N'Não definido', 0, 0, N'N/D', 0, 0, 0, 0, N'N/D', 0);
END;
