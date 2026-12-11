# Guia: análises em Power BI

O resultado é um único ficheiro Power BI (`MoreRhythm.pbix`) com uma página por análise: 10 páginas para as análises do enunciado (A1 a A10) e 10 para as análises à escolha (E1 a E10). Cada página tem um título com a pergunta, o visual e os filtros da página. Uma página por análise facilita as capturas para o relatório e a demonstração na discussão, em que o professor pode pedir para fazer *drill down* ao vivo.

Os valores de cada página podem ser confirmados com a consulta correspondente em `Consultas_Analises.sql`.

---

## Parte 0. Preparação

**0.1** Instala o Power BI Desktop no Windows (Microsoft Store ou site da Microsoft).

**0.2** Confirma que o data mart está carregado: no SSMS, a `MoreRhythm_DM.dbo.Fact_Sales` tem de ter 93 linhas.

**0.3** Abre o Power BI Desktop e vai a **File > Options and settings > Options > Current File > Data Load**. Desmarca **Auto date/time**.

**O que faz:** por omissão, o Power BI cria uma tabela de datas escondida para cada coluna de data e mostra-a como hierarquia automática. Isso duplicava a nossa `Dim_Date` e baralhava as listas de campos. Com a opção desligada, as hierarquias de tempo são as que criamos a partir da `Dim_Date`.

---

## Parte 1. Ligação ao data mart

**1.1** **Home > Get data > SQL Server**.
- Server: o mesmo que tens no parâmetro `ServerName` do projeto (por exemplo `localhost`).
- Database: `MoreRhythm_DM`.
- Data Connectivity mode: **Import**.

**1.2** Se pedir autenticação, escolhe **Windows** e usa as credenciais atuais.

**1.3** No Navigator, marca as oito tabelas: `Dim_Date`, `Dim_Product`, `Dim_Customer`, `Dim_Supplier`, `Dim_Employee`, `Dim_Currency`, `Fact_Sales` e `Fact_Exchange_Rate`. Clica em **Load**.

**O que faz:** o modo Import copia os dados para dentro do ficheiro. Com estes volumes é o mais rápido e permite usar todas as funções do DAX. Se a base de dados mudar, carrega-se em **Refresh** para voltar a ler.

---

## Parte 2. Modelo

**2.1 Relações.** Abre a vista **Model** (terceiro ícone à esquerda). O Power BI deve ter criado sozinho as relações de `Fact_Sales` com as seis dimensões e de `Fact_Exchange_Rate` com `Dim_Date`, porque as colunas têm o mesmo nome. Confirma que estão todas, com cardinalidade **Many to one (*:1)** e Cross filter direction **Single**:

| De | Para |
|---|---|
| Fact_Sales[date_key] | Dim_Date[date_key] |
| Fact_Sales[product_key] | Dim_Product[product_key] |
| Fact_Sales[customer_key] | Dim_Customer[customer_key] |
| Fact_Sales[supplier_key] | Dim_Supplier[supplier_key] |
| Fact_Sales[employee_key] | Dim_Employee[employee_key] |
| Fact_Sales[currency_key] | Dim_Currency[currency_key] |
| Fact_Exchange_Rate[date_key] | Dim_Date[date_key] |

**2.2 Moedas das taxas.** Cria à mão duas relações: arrasta `Fact_Exchange_Rate[source_currency_key]` para `Dim_Currency[currency_key]` e depois `Fact_Exchange_Rate[destination_currency_key]` para `Dim_Currency[currency_key]`. A segunda fica tracejada (inativa).

**O que faz:** o Power BI só deixa uma relação ativa entre duas tabelas. A da moeda de destino fica inativa, como está escrito no relatório (secção 10.1). A medida em libras não precisa de nenhuma das duas, porque procura a taxa diretamente.

Se aparecer alguma relação que não esteja nestas listas, apaga-a (clique direito > Delete).

**2.3 Esconder as chaves.** Nas duas tabelas de factos, clica com o botão direito em cada coluna `*_key` e escolhe **Hide in report view**.

**O que faz:** as chaves não têm significado para quem analisa. Escondidas, a lista de campos fica só com os atributos das dimensões e as medidas.

**2.4 Não somar atributos numéricos.** Na vista **Table**, seleciona em `Dim_Date` as colunas `year`, `semester`, `quarter`, `four_month_period`, `month_number`, `week_number`, `day_number` e `day_number_week`. Em cada uma, em **Column tools > Summarization**, escolhe **Don't summarize**.

**O que faz:** o Power BI trata colunas numéricas como valores a somar. Sem isto, arrastar o ano para um visual mostrava "Soma de year" em vez dos anos.

**2.5 Ordenar os nomes.** Na `Dim_Date`, seleciona `month_name` e em **Column tools > Sort by column** escolhe `month_number`. Faz o mesmo para `day_of_week` com `day_number_week`.

**O que faz:** sem isto, os meses aparecem por ordem alfabética (Abril, Fevereiro, Janeiro...).

**2.6 Coluna da equipa.** Seleciona `Dim_Employee` e escolhe **Table tools > New column**:
```
Equipa = IF(ISBLANK(Dim_Employee[chief_number]), Dim_Employee[employee_name], Dim_Employee[chief_name])
```
**O que faz:** os responsáveis não têm chefe (`chief_name` é "Não aplicável"). Com esta coluna, cada responsável aparece como a sua própria equipa, que é a regra da análise E4 e da consulta SQL.

---

## Parte 3. Hierarquias

Na lista de campos (painel **Data**), clica com o botão direito no primeiro nível e escolhe **Create hierarchy**. Depois arrasta os outros níveis para dentro da hierarquia, pela ordem indicada, e muda-lhe o nome (clique direito > Rename).

| Tabela | Nome | Níveis |
|---|---|---|
| Dim_Date | Calendário | year > semester > quarter > month_name > day_number |
| Dim_Date | Quadrimestres | year > four_month_period > month_name |
| Dim_Product | Produto | category_name > family_name > product_designation |
| Dim_Customer | Geografia do cliente | zone_name > city > locality > customer_name |
| Dim_Customer | Tipo de cliente | customer_type > customer_name |
| Dim_Supplier | Fornecedor | zone_name > supplier_name |
| Dim_Employee | Equipa comercial | Equipa > employee_name |

**O que faz:** uma hierarquia arrastada para um visual já leva todos os níveis pela ordem certa. As setas do visual permitem então descer (*drill down*) e subir (*roll up*) entre níveis. Também se pode pôr vários campos soltos nas linhas, que funcionam da mesma forma. As hierarquias poupam esse trabalho nas análises que se repetem.

---

## Parte 4. Medidas

**4.1** **Home > Enter data**. Muda o nome da tabela para `Medidas` e clica em **Load**, sem escrever nada.

**4.2** Seleciona a tabela `Medidas` e cria cada medida com **Table tools > New measure**, uma de cada vez:

```
Total com IVA = SUM(Fact_Sales[value_with_vat_eur])
Total sem IVA = SUM(Fact_Sales[value_without_vat_eur])
IVA = SUM(Fact_Sales[vat_amount_eur])
Frete = SUM(Fact_Sales[allocated_freight_eur])
Quantidade = SUM(Fact_Sales[quantity])
Faturas = DISTINCTCOUNT(Fact_Sales[invoice_stamp_id])
Valor por fatura = DIVIDE([Total com IVA], [Faturas])
Peso do frete = DIVIDE([Frete], [Total sem IVA])
Mês anterior =
    VAR m = MAX(Dim_Date[month_number])
    VAR a = MAX(Dim_Date[year])
    RETURN CALCULATE([Total com IVA], REMOVEFILTERS(Dim_Date),
                     Dim_Date[year] = IF(m = 1, a - 1, a),
                     Dim_Date[month_number] = IF(m = 1, 12, m - 1))
Variação mensal = DIVIDE([Total com IVA] - [Mês anterior], [Mês anterior])
Quota = DIVIDE([Total sem IVA], CALCULATE([Total sem IVA], ALL(Dim_Supplier)))
Valor de tabela = SUMX(Fact_Sales, Fact_Sales[quantity] * RELATED(Dim_Product[current_sell_price]))
Diferença de preço = [Valor de tabela] - [Total sem IVA]
Total em GBP =
    VAR eur = LOOKUPVALUE(Dim_Currency[currency_key], Dim_Currency[currency_code], "EUR")
    VAR gbp = LOOKUPVALUE(Dim_Currency[currency_key], Dim_Currency[currency_code], "GBP")
    RETURN SUMX(Fact_Sales, Fact_Sales[value_with_vat_eur] *
           LOOKUPVALUE(Fact_Exchange_Rate[source_destination_rate],
                       Fact_Exchange_Rate[date_key], Fact_Sales[date_key],
                       Fact_Exchange_Rate[source_currency_key], eur,
                       Fact_Exchange_Rate[destination_currency_key], gbp))
```

**4.3** Apaga a coluna `Column1` da tabela `Medidas`. A tabela passa a ter só medidas e o Power BI mostra-a no topo da lista.

**4.4 Formatos.** Seleciona cada medida e, em **Measure tools**:
- valores em euros (Total com IVA, Total sem IVA, IVA, Frete, Valor por fatura, Valor de tabela, Diferença de preço, Mês anterior): **Currency**, € Euro, 2 casas decimais. No Frete usa 3 casas;
- Total em GBP: **Currency**, £;
- Peso do frete, Variação mensal e Quota: **Percentage**, 2 casas;
- Quantidade e Faturas: **Whole number**.

**O que faz:** as medidas são os valores que os visuais agregam. Ficam todas em Euro, a moeda de uniformização. A medida do mês anterior filtra o ano e o mês diretamente, porque as funções de tempo do DAX exigem uma tabela de datas contínua e a `Dim_Date` tem o membro 0 (secção 10.1 do relatório).

---

## Parte 5. Páginas

Para cada análise:
1. Cria uma página nova (o **+** em baixo) e muda-lhe o nome (duplo clique no separador) para o código da tabela abaixo.
2. **Insert > Text box** no topo, com a pergunta da análise como título.
3. Insere o visual indicado e arrasta os campos para as caixas do painel **Visualizations**.
4. Abre o painel **Filters** e arrasta os campos da coluna "Filtros" para **Filters on this page**. Em cada filtro escolhe **Basic filtering** e marca o valor pedido.

**Drill down e roll up na matriz:** com uma hierarquia nas linhas, aparecem setas no canto do visual.
- A seta dupla para baixo (**Go to the next level in the hierarchy**) desce um nível para todas as linhas.
- O tridente (**Expand all down one level**) mostra os dois níveis ao mesmo tempo, com subtotais.
- Para descer só numa linha, ativa a seta simples (**Click to turn on drill down**) e clica nessa linha.
- A seta para cima volta ao nível anterior (*roll up*).

Na matriz, ativa também **Format > Row subtotals** e **Column subtotals**, para se verem os totais de cada nível.

### Análises do enunciado

| Página | Visual | Linhas | Colunas | Valores | Filtros da página |
|---|---|---|---|---|---|
| A1 | Matrix | Dim_Customer[zone_name] | Dim_Product[category_name] | Total com IVA | year = 2025, semester = 1 |
| A2 | Matrix | Dim_Customer[city] | Dim_Product[family_name] | Frete | year = 2025, month_number = 2 |
| A3 | Matrix | Dim_Supplier[supplier_name] | Dim_Employee[employee_name] | Quantidade | year = 2025, quarter = 1 |
| A4 | Table | customer_name, employee_name | | Total sem IVA, IVA | year = 2025 |
| A5 | Matrix | hierarquia Produto | Dim_Date[month_name] | Total com IVA | year = 2025, is_last_day_month = 1 |
| A6 | Matrix | family_name > product_designation | | Total com IVA | year = 2025, week_number = 14, Dim_Customer[zone_name] = Norte |
| A7 | Matrix | hierarquia Tipo de cliente | Dim_Product[product_designation] | Quantidade | year = 2025, four_month_period = 1 |
| A8 | Matrix | Dim_Customer[city] | Dim_Product[family_name] | IVA | year = 2025, season = Primavera |
| A9 | Matrix | Dim_Customer: zone_name > customer_name | Dim_Date: quarter > month_name | Total sem IVA | year = 2025, category_name = Ar, Cordas, Membranas |
| A10 | Matrix | hierarquia Fornecedor | Dim_Customer: zone_name > customer_name | Total com IVA, Quantidade | year = 2025, quarter = 2, is_weekend = 0, is_holiday = 0, family_name = Acessórios, Artigos de Pilhas |

Notas:
- **A5 e A6:** para a captura, usa "Expand all down one level" até ao produto, para se ver o *drill down*.
- **A7:** a captura deve mostrar o nível Tipo de cliente fechado (*roll up*) e um tipo aberto até aos clientes.
- **A9 e A10:** têm hierarquias nas linhas e nas colunas. Ativa o *drill down* nas duas (as setas aparecem quando passas o rato por cima dos cabeçalhos).
- **Períodos sem vendas:** a amostra só tem vendas entre 31 de janeiro e 1 de maio de 2025. Algumas páginas mostram poucos dados, e a A10 tem apenas duas linhas. Isto é esperado e está explicado no relatório.

### Análises à escolha

| Página | Visual | Eixo / Linhas | Legenda / Colunas | Valores | Filtros |
|---|---|---|---|---|---|
| E1 | Clustered column chart | hierarquia Calendário | | Total com IVA | |
| E2 | Matrix | hierarquia Produto | | Quantidade, Total sem IVA (ordenar por Quantidade) | |
| E3 | Matrix + Clustered bar chart | hierarquia Geografia do cliente (no gráfico só zone_name) | | Total com IVA | |
| E4 | Matrix | hierarquia Equipa comercial | Dim_Date[quarter] | Total sem IVA | year = 2025 |
| E5 | Clustered bar chart | family_classification > family_name | | Peso do frete | |
| E6 | Matrix | category_name > product_designation | | Quantidade, Valor de tabela, Total sem IVA, Diferença de preço | |
| E7 | Line chart + Matrix | month_name | category_name | Gráfico: Total com IVA. Matriz: Total com IVA, Mês anterior, Variação mensal | year = 2025 |
| E8 | Matrix | hierarquia Tipo de cliente | | Faturas, Valor por fatura | |
| E9 | Donut chart + Matrix | Gráfico: supplier_name. Matriz: nationality > hierarquia Fornecedor | | Gráfico: Total sem IVA. Matriz: Total sem IVA, Quota | |
| E10 | Table | year, month_name | | Total com IVA, Total em GBP | |

---

## Parte 6. Guardar, capturas e relatório

**6.1** **File > Save as**, na pasta `development\parte_2\PowerBI\` do repositório, com o nome `MoreRhythm.pbix`. Faz commit do ficheiro.

**6.2** O `.pbix` é um ficheiro binário e o Git não junta alterações de duas pessoas. Só um de vocês o edita de cada vez: quem acaba faz commit e push, e o outro faz pull antes de começar.

**6.3 Capturas:** em cada página, **Windows + Shift + S**, seleciona a área do visual e cola no Word, no lugar do "[Inserir imagem: Análise ... em Power BI]" correspondente. Apaga depois o texto amarelo.

**6.4 Confirmação:** antes de colar, compara os totais da página com o resultado da consulta da mesma análise em `Consultas_Analises.sql`. Se não baterem certo, o problema costuma estar num filtro da página ou numa relação do modelo.
