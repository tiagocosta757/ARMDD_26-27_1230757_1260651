-- Consultas SQL das 20 análises do relatório final (secção 10), sobre MoreRhythm_DM.
USE MoreRhythm_DM;
GO

-- Análise indicada 1
SELECT c.zone_name, p.category_name, SUM(f.value_with_vat_eur) AS total_com_iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
WHERE d.year = 2025 AND d.semester = 1
GROUP BY c.zone_name, p.category_name
ORDER BY c.zone_name, p.category_name;

-- Análise indicada 2
SELECT c.city, p.family_name, SUM(f.allocated_freight_eur) AS frete
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
WHERE d.year = 2025 AND d.month_number = 2
GROUP BY c.city, p.family_name
ORDER BY c.city, p.family_name;

-- Análise indicada 3
SELECT s.supplier_name, e.employee_name, SUM(f.quantity) AS quantidade
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Supplier AS s ON s.supplier_key = f.supplier_key
JOIN dbo.Dim_Employee AS e ON e.employee_key = f.employee_key
WHERE d.year = 2025 AND d.quarter = 1
GROUP BY s.supplier_name, e.employee_name
ORDER BY s.supplier_name, e.employee_name;

-- Análise indicada 4
SELECT c.customer_name, e.employee_name,
       SUM(f.value_without_vat_eur) AS sem_iva, SUM(f.vat_amount_eur) AS iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
JOIN dbo.Dim_Employee AS e ON e.employee_key = f.employee_key
WHERE d.year = 2025
GROUP BY c.customer_name, e.employee_name
ORDER BY c.customer_name, e.employee_name;

-- Análise indicada 5
SELECT p.category_name, p.product_designation, SUM(f.value_with_vat_eur) AS total_com_iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
WHERE d.year = 2025 AND d.is_last_day_month = 1
GROUP BY ROLLUP (p.category_name, p.product_designation)
ORDER BY p.category_name, p.product_designation;

-- Análise indicada 6
SELECT p.family_name, p.product_designation, SUM(f.value_with_vat_eur) AS total_com_iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
WHERE d.year = 2025 AND d.week_number = 14 AND c.zone_name = 'Norte'
GROUP BY ROLLUP (p.family_name, p.product_designation)
ORDER BY p.family_name, p.product_designation;

-- Análise indicada 7
SELECT c.customer_type, c.customer_name, p.product_designation, SUM(f.quantity) AS quantidade
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
WHERE d.year = 2025 AND d.four_month_period = 1
GROUP BY ROLLUP (c.customer_type, c.customer_name), p.product_designation
ORDER BY c.customer_type, c.customer_name, p.product_designation;

-- Análise indicada 8
SELECT c.city, p.family_name, SUM(f.vat_amount_eur) AS iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
WHERE d.year = 2025 AND d.season = 'Primavera'
GROUP BY c.city, p.family_name
ORDER BY c.city, p.family_name;

-- Análise indicada 9
SELECT c.zone_name, c.customer_name, d.quarter, d.month_number,
       SUM(f.value_without_vat_eur) AS sem_iva_sem_frete
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
WHERE d.year = 2025 AND p.category_name IN ('Ar', 'Cordas', 'Membranas')
GROUP BY ROLLUP (c.zone_name, c.customer_name), ROLLUP (d.quarter, d.month_number)
ORDER BY c.zone_name, c.customer_name, d.quarter, d.month_number;

-- Análise indicada 10
SELECT s.zone_name AS zona_fornecedor, s.supplier_name,
       c.zone_name AS zona_cliente, c.customer_name,
       SUM(f.value_with_vat_eur) AS total_com_iva, SUM(f.quantity) AS quantidade
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Supplier AS s ON s.supplier_key = f.supplier_key
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
WHERE d.year = 2025 AND d.quarter = 2 AND d.is_weekend = 0 AND d.is_holiday = 0
  AND p.family_name IN ('Acessórios', 'Artigos de Pilhas')
GROUP BY ROLLUP (s.zone_name, s.supplier_name), ROLLUP (c.zone_name, c.customer_name)
ORDER BY zona_fornecedor, s.supplier_name, zona_cliente, c.customer_name;

-- Análise à escolha 1: Evolução das vendas ao longo do tempo
SELECT d.year, d.semester, d.quarter, d.month_number, SUM(f.value_with_vat_eur) AS total_com_iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
GROUP BY ROLLUP (d.year, d.semester, d.quarter, d.month_number)
ORDER BY d.year, d.semester, d.quarter, d.month_number;

-- Análise à escolha 2: Produtos mais vendidos por categoria e família
SELECT p.category_name, p.family_name, p.product_designation,
       SUM(f.quantity) AS quantidade, SUM(f.value_without_vat_eur) AS sem_iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
GROUP BY ROLLUP (p.category_name, p.family_name, p.product_designation)
ORDER BY p.category_name, p.family_name, p.product_designation;

-- Análise à escolha 3: Distribuição geográfica das vendas
SELECT c.zone_name, c.city, c.locality, c.customer_name, SUM(f.value_with_vat_eur) AS total_com_iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
GROUP BY ROLLUP (c.zone_name, c.city, c.locality, c.customer_name)
ORDER BY c.zone_name, c.city, c.locality, c.customer_name;

-- Análise à escolha 4: Vendas por equipa comercial
SELECT CASE WHEN e.chief_number IS NULL THEN e.employee_name ELSE e.chief_name END AS equipa,
       e.employee_name, d.quarter, SUM(f.value_without_vat_eur) AS sem_iva
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Employee AS e ON e.employee_key = f.employee_key
WHERE d.year = 2025
GROUP BY ROLLUP (CASE WHEN e.chief_number IS NULL THEN e.employee_name ELSE e.chief_name END, e.employee_name), d.quarter
ORDER BY equipa, e.employee_name, d.quarter;

-- Análise à escolha 5: Peso do frete no valor das vendas por família
SELECT p.family_classification, p.family_name,
       SUM(f.allocated_freight_eur) AS frete, SUM(f.value_without_vat_eur) AS sem_iva,
       CAST(100.0 * SUM(f.allocated_freight_eur) / NULLIF(SUM(f.value_without_vat_eur), 0) AS DECIMAL(6,2)) AS peso_frete_pct
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
GROUP BY ROLLUP (p.family_classification, p.family_name)
ORDER BY peso_frete_pct DESC;

-- Análise à escolha 6: Diferença entre o preço de tabela e o preço praticado
SELECT p.category_name, p.product_designation,
       SUM(f.quantity) AS quantidade,
       SUM(f.quantity * p.current_sell_price) AS valor_tabela,
       SUM(f.value_without_vat_eur) AS valor_praticado,
       SUM(f.quantity * p.current_sell_price) - SUM(f.value_without_vat_eur) AS diferenca
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
GROUP BY ROLLUP (p.category_name, p.product_designation)
ORDER BY p.category_name, p.product_designation;

-- Análise à escolha 7: Variação mensal das vendas por categoria
WITH m AS
(
    SELECT p.category_name, d.year, d.month_number, SUM(f.value_with_vat_eur) AS total
    FROM dbo.Fact_Sales AS f
    JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
    JOIN dbo.Dim_Product AS p ON p.product_key = f.product_key
    GROUP BY p.category_name, d.year, d.month_number
)
SELECT category_name, year, month_number, total,
       LAG(total) OVER (PARTITION BY category_name ORDER BY year, month_number) AS mes_anterior,
       CAST(100.0 * (total - LAG(total) OVER (PARTITION BY category_name ORDER BY year, month_number))
            / NULLIF(LAG(total) OVER (PARTITION BY category_name ORDER BY year, month_number), 0) AS DECIMAL(8,2)) AS variacao_pct
FROM m
ORDER BY category_name, year, month_number;

-- Análise à escolha 8: Valor médio por fatura por tipo de cliente
SELECT c.customer_type, c.customer_name,
       COUNT(DISTINCT f.invoice_stamp_id) AS faturas,
       SUM(f.value_with_vat_eur) AS total_com_iva,
       CAST(SUM(f.value_with_vat_eur) / COUNT(DISTINCT f.invoice_stamp_id) AS DECIMAL(12,2)) AS valor_medio_fatura
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Customer AS c ON c.customer_key = f.customer_key
GROUP BY ROLLUP (c.customer_type, c.customer_name)
ORDER BY c.customer_type, c.customer_name;

-- Análise à escolha 9: Quota de cada fornecedor nas vendas
SELECT s.nationality, s.zone_name, s.supplier_name,
       SUM(f.value_without_vat_eur) AS sem_iva,
       CAST(100.0 * SUM(f.value_without_vat_eur) / SUM(SUM(f.value_without_vat_eur)) OVER () AS DECIMAL(6,2)) AS quota_pct
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Supplier AS s ON s.supplier_key = f.supplier_key
GROUP BY s.nationality, s.zone_name, s.supplier_name
ORDER BY sem_iva DESC;

-- Análise à escolha 10: Vendas mensais convertidas para libras
SELECT d.year, d.month_number,
       SUM(f.value_with_vat_eur) AS total_eur,
       CAST(SUM(f.value_with_vat_eur * r.source_destination_rate) AS DECIMAL(12,2)) AS total_gbp
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON d.date_key = f.date_key
JOIN dbo.Dim_Currency AS ce ON ce.currency_code = 'EUR'
JOIN dbo.Dim_Currency AS cg ON cg.currency_code = 'GBP'
JOIN dbo.Fact_Exchange_Rate AS r
  ON r.date_key = f.date_key
 AND r.source_currency_key = ce.currency_key
 AND r.destination_currency_key = cg.currency_key
GROUP BY d.year, d.month_number
ORDER BY d.year, d.month_number;
