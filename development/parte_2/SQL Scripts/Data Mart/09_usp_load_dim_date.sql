-- dbo.usp_load_dim_date: geração da dimensão Dim_Date (secção 6.3 do relatório)
-- Gera um registo por dia para os anos completos entre @start_date e @end_date e insere apenas as
-- datas que ainda não existem, pelo que pode ser executado em todas as cargas sem duplicar registos.
-- Não depende de @@DATEFIRST nem do idioma da sessão: os nomes dos dias e dos meses são atribuídos
-- explicitamente e o dia da semana segue a norma ISO 8601 (1 = Segunda-feira, 7 = Domingo).
-- Feriados nacionais (Código do Trabalho, art. 234.º): dez de data fixa e três dependentes da Páscoa,
-- calculada pelo algoritmo de Meeus/Jones/Butcher. Entre 2013 e 2015 o Corpo de Deus, o 5 de outubro,
-- o 1 de novembro e o 1 de dezembro estiveram suspensos e não são marcados como feriado.
-- Executado pelo package Load Dim_Date; criado (ou atualizado) em cada execução do package Create DM.
CREATE OR ALTER PROCEDURE [dbo].[usp_load_dim_date]
    @start_date DATE,
    @end_date   DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @first DATE = DATEFROMPARTS(YEAR(@start_date), 1, 1);
    DECLARE @last  DATE = DATEFROMPARTS(YEAR(@end_date), 12, 31);
    DECLARE @days  INT  = DATEDIFF(DAY, @first, @last) + 1;

    WITH numbers AS
    (
        SELECT TOP (@days) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
        FROM sys.all_objects AS a CROSS JOIN sys.all_objects AS b
    ),
    calendar AS
    (
        SELECT dt.full_date,
               YEAR(dt.full_date)  AS yr,
               MONTH(dt.full_date) AS mo,
               DAY(dt.full_date)   AS dy,
               DATEDIFF(DAY, '19000101', dt.full_date) % 7 + 1 AS dow,   -- 01-01-1900 foi segunda-feira
               ea.easter
        FROM numbers
        CROSS APPLY (SELECT DATEADD(DAY, numbers.n, @first) AS full_date) AS dt
        CROSS APPLY (SELECT YEAR(dt.full_date) AS y) AS y
        CROSS APPLY (SELECT y.y % 19 AS a, y.y / 100 AS b, y.y % 100 AS c) AS s1
        CROSS APPLY (SELECT s1.b / 4 AS d, s1.b % 4 AS e, (s1.b + 8) / 25 AS f) AS s2
        CROSS APPLY (SELECT (s1.b - s2.f + 1) / 3 AS g) AS s3
        CROSS APPLY (SELECT (19 * s1.a + s1.b - s2.d - s3.g + 15) % 30 AS h, s1.c / 4 AS i, s1.c % 4 AS k) AS s4
        CROSS APPLY (SELECT (32 + 2 * s2.e + 2 * s4.i - s4.h - s4.k) % 7 AS l) AS s5
        CROSS APPLY (SELECT (s1.a + 11 * s4.h + 22 * s5.l) / 451 AS m) AS s6
        CROSS APPLY (SELECT DATEFROMPARTS(y.y,
                                          (s4.h + s5.l - 7 * s6.m + 114) / 31,
                                          (s4.h + s5.l - 7 * s6.m + 114) % 31 + 1) AS easter) AS ea
    ),
    holidays AS
    (
        SELECT c.*,
               CASE
                   WHEN c.mo = 1  AND c.dy = 1  THEN N'Ano Novo'
                   WHEN c.full_date = DATEADD(DAY, -2, c.easter) THEN N'Sexta-feira Santa'
                   WHEN c.full_date = c.easter THEN N'Domingo de Páscoa'
                   WHEN c.mo = 4  AND c.dy = 25 THEN N'Dia da Liberdade'
                   WHEN c.mo = 5  AND c.dy = 1  THEN N'Dia do Trabalhador'
                   WHEN c.full_date = DATEADD(DAY, 60, c.easter) AND c.yr NOT BETWEEN 2013 AND 2015 THEN N'Corpo de Deus'
                   WHEN c.mo = 6  AND c.dy = 10 THEN N'Dia de Portugal'
                   WHEN c.mo = 8  AND c.dy = 15 THEN N'Assunção de Nossa Senhora'
                   WHEN c.mo = 10 AND c.dy = 5  AND c.yr NOT BETWEEN 2013 AND 2015 THEN N'Implantação da República'
                   WHEN c.mo = 11 AND c.dy = 1  AND c.yr NOT BETWEEN 2013 AND 2015 THEN N'Dia de Todos os Santos'
                   WHEN c.mo = 12 AND c.dy = 1  AND c.yr NOT BETWEEN 2013 AND 2015 THEN N'Restauração da Independência'
                   WHEN c.mo = 12 AND c.dy = 8  THEN N'Imaculada Conceição'
                   WHEN c.mo = 12 AND c.dy = 25 THEN N'Natal'
               END AS holiday
        FROM calendar AS c
    )
    INSERT INTO [dbo].[Dim_Date]
        ([date_key], [full_date], [day_number], [day_of_week], [day_number_week], [is_weekend],
         [is_holiday], [holiday_name], [week_number], [month_number], [month_name], [quarter],
         [four_month_period], [semester], [year], [season], [is_last_day_month])
    SELECT h.yr * 10000 + h.mo * 100 + h.dy,
           h.full_date,
           h.dy,
           CASE h.dow WHEN 1 THEN N'Segunda-feira' WHEN 2 THEN N'Terça-feira' WHEN 3 THEN N'Quarta-feira'
                      WHEN 4 THEN N'Quinta-feira'  WHEN 5 THEN N'Sexta-feira' WHEN 6 THEN N'Sábado'
                      ELSE N'Domingo' END,
           h.dow,
           CASE WHEN h.dow IN (6, 7) THEN 1 ELSE 0 END,
           CASE WHEN h.holiday IS NOT NULL THEN 1 ELSE 0 END,
           COALESCE(h.holiday, N'Não aplicável'),
           DATEPART(ISO_WEEK, h.full_date),
           h.mo,
           CASE h.mo WHEN 1 THEN N'Janeiro' WHEN 2 THEN N'Fevereiro' WHEN 3 THEN N'Março' WHEN 4 THEN N'Abril'
                     WHEN 5 THEN N'Maio' WHEN 6 THEN N'Junho' WHEN 7 THEN N'Julho' WHEN 8 THEN N'Agosto'
                     WHEN 9 THEN N'Setembro' WHEN 10 THEN N'Outubro' WHEN 11 THEN N'Novembro'
                     ELSE N'Dezembro' END,
           (h.mo - 1) / 3 + 1,
           (h.mo - 1) / 4 + 1,
           CASE WHEN h.mo <= 6 THEN 1 ELSE 2 END,
           h.yr,
           CASE WHEN h.mo * 100 + h.dy BETWEEN 320 AND 620  THEN N'Primavera'
                WHEN h.mo * 100 + h.dy BETWEEN 621 AND 922  THEN N'Verão'
                WHEN h.mo * 100 + h.dy BETWEEN 923 AND 1220 THEN N'Outono'
                ELSE N'Inverno' END,
           CASE WHEN h.full_date = EOMONTH(h.full_date) THEN 1 ELSE 0 END
    FROM holidays AS h
    WHERE NOT EXISTS (SELECT 1 FROM [dbo].[Dim_Date] AS x WHERE x.[full_date] = h.full_date);
END;
