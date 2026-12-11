# Alterações a fazer no relatório final

Decisões tomadas durante a implementação (parte 2) que alteram ou completam o relatório da parte 1. Cada entrada indica a secção do relatório revisto (`development/parte_1/1230757_1260651_revisto.docx`) que tem de ser atualizada.

## Modelo dimensional (secção 3.4)

- **Dim_Date, `day_of_week`:** passa de VARCHAR(10) para VARCHAR(15), porque "Segunda-feira" tem 13 caracteres. Alterar também no Visual Paradigm.
- **Membro por omissão:** nos atributos de texto com menos de 13 caracteres (`postal_code`, `currency_code`, `month_name`, `season`, `currency_symbol`), o valor por omissão é `N/D`, porque "Não definido" não cabe. O código postal omisso passa a `N/D` em todo o processo, em vez de "Não def." (tabela 42).
- **Atributos obrigatórios:** todos os atributos das dimensões são NOT NULL, exceto `chief_number` e `row_expiration_date`.

## Estruturas da staging area (secção 5)

- **Chaves estrangeiras:** a staging area não tem chaves estrangeiras. A extração é incremental e uma linha de fatura alterada pode chegar sem o cabeçalho. A integridade é validada pelo ETL, que desvia os órfãos para as tabelas `err_*`. Retirar a indicação FK das tabelas 13 a 23.
- **Tabela nova `etl_extraction_control`:** guarda, por tabela de origem, a data e hora mais recente já extraída (marca de água) e a data da última extração.
- **Ciclo de vida das tabelas:**
    - As `stg_*` são esvaziadas no início de cada extração e só guardam o lote atual.
    - `stg_clean_*`, `stg_customer_map` e `err_*` são persistentes.
    - `stg_exchange_rates` ainda está por decidir com o package Extract Master Data.
- **`stg_clean_customers` (tabela 25):** coluna nova `seller_number` INT, que permite atualizar o nome do vendedor em todos os clientes.
- **Tabelas de trabalho novas:**
    - `stg_customer_candidates`: lote de clientes validados e limpos;
    - `stg_customer_duplicates`: resultado da deteção de duplicados (Lookup, Fuzzy Lookup e Fuzzy Grouping).

## Mapeamento e extração (secção 6.1)

- **Extração incremental:** registos com a data/hora mais recente entre criação e alteração igual ou posterior à marca de água. Usa-se "igual ou posterior" para não perder registos gravados no mesmo instante da marca.
- **Unidade de extração das vendas:** é a fatura. Se mudar o cabeçalho ou qualquer linha, são extraídos o cabeçalho e todas as linhas, porque a repartição do frete precisa do número de linhas original.

## Deduplicação de clientes (secção 6.2.1): reescrever a secção

A implementação segue o padrão do exercício 8 das aulas e substitui os três critérios determinísticos (contribuinte, conta bancária, morada com código postal) e a sobrevivência atributo a atributo descritos na parte 1. Justificação: nos dados, os únicos clientes que partilham código postal são os três pares duplicados (5/26, 8/22 e 10/18), pelo que a comparação aproximada com o código postal exato dá o mesmo resultado, com uma implementação mais simples e alinhada com os componentes das aulas.

- **Limpeza:** a consulta da origem do Data Flow "Validate and Clean Customers" aplica as regras da tabela 42 (espaços, valores por omissão, separação do código postal e da cidade, contribuinte genérico). Os clientes sem nome ou com zona inexistente vão para `err_customers`.
- **Contribuinte genérico:** qualquer valor composto só por zeros (`0`, `00`, `000000000`), como nos clientes 2, 24 e 25.
- **Clientes genéricos sem morada nem código postal** (2 e 20): ficam fora da comparação.
- **Deteção de duplicados, num Data Flow com três passos:**
    1. Lookup exato contra os clientes já consolidados (`stg_clean_customers`, como a tabela de clientes existentes do exemplo), por nome, morada e código postal.
    2. Fuzzy Lookup contra os mesmos clientes, nos que não tiveram correspondência exata: nome e morada comparados de forma aproximada, código postal de forma exata. Limiar: **(registar o valor final)**.
    3. Fuzzy Grouping entre os clientes do lote que sobram, com as mesmas colunas e o código postal exato. Limiar: **(registar o valor final)**.
- **Identificador canónico:**
    - duplicado de um cliente existente: o número desse cliente, que fica estável entre execuções e não obriga a mudar chaves já carregadas;
    - duplicado dentro do lote: o menor número do grupo (MIN(number), como na parte 1);
    - sem duplicados: o próprio número.
- **Sobrevivência:** o cliente consolidado fica com os valores do registo mais recente do grupo, ou seja, o registo inteiro e não atributo a atributo. Nos três pares atuais o registo mais recente tem todos os atributos preenchidos, por isso o resultado é o mesmo. Limitação a referir: se o registo mais recente tiver um campo vazio que o mais antigo tem preenchido, esse valor não é aproveitado.
- **`match_type` (tabela 24):** passa a ter os valores Único, Canónico, Exato, Aproximado e Duplicado no lote.
- **Objetos SQL:** o procedimento `usp_consolidate_customers` (identificador canónico, `stg_customer_map`, consolidação e atualização da zona e do vendedor). A consulta de limpeza fica no próprio package, na origem do Data Flow.
- **Cliente alterado:** um cliente que já existia e volta no lote pode encontrar-se a si próprio na referência. Nesse caso não é tratado como duplicado.
- **Cidade em códigos postais de cinco dígitos:** é o texto entre o código e o primeiro hífen ou vírgula. Por exemplo, "28108 Alcobendas - Madrid, España" dá "Alcobendas".

## Dimensão de data (secção 6.3)

- **Geração:** é feita pelo procedimento `usp_load_dim_date`, chamado pelo package Load Dim_Date com o intervalo de datas das faturas e das taxas de câmbio. Só insere datas novas. Justificar face ao método das aulas (Excel e Analysis Services): feriados móveis, estação e quadrimestre calculados, e intervalo alargado automaticamente.
- **Feriados:** de 2013 a 2015 o Corpo de Deus, o 5 de outubro, o 1 de novembro e o 1 de dezembro estiveram suspensos e não são marcados.

## SCD da Dim_Customer (secção 6.3, tabela 42)

- **Origem do SCD:** o componente Slowly Changing Dimension lê todos os clientes de `stg_clean_customers` em cada execução. Antes disso, o nome da zona e o nome do vendedor são atualizados em todos os clientes. Assim, uma mudança de nome de uma zona ou de um vendedor é detetada (Tipo 2) em todos os clientes afetados.
- **Datas de validade:**
    - `row_effective_date` é 1900-01-01 para clientes novos e `source_update_date` para novas versões.
    - A versão substituída fica com `row_expiration_date` igual à `source_update_date` da nova versão.

## Carga da Fact_Sales (secções 5, 6.2.2 a 6.4)

- **Sem procedimentos:** a limpeza das vendas é feita no package Load Fact_Sales, em dois Data Flows antes da carga, como nos exemplos das aulas. Os cálculos (contagem de linhas por fatura, correção do sinal, repartição do frete e conversão para Euro) ficam na consulta de origem. As validações usam Lookups e Conditional Splits, e cada rejeição recebe o código numa Derived Column e segue para a tabela de erros.
- **Tabela nova `stg_clean_invoices` (secção 5):**
    - guarda as faturas do lote que passaram a validação, com o cliente canónico, o empregado, a moeda em código ISO, o frete recuperado e a taxa de câmbio;
    - é limpa no início de cada execução;
    - acrescentar à lista de tabelas da staging area.
- **Códigos de erro:**
    - Novo código `INV_INVALID_VAL` (err_invoices): data em falta, ou valores de cabeçalho em falta ou negativos. Acrescentar aos já existentes (`INV_FK_CUST`, `INV_FK_EMP`, `INV_NO_RATE` e `INV_FREIGHT_PREC`).
    - As linhas de uma fatura rejeitada ficam com `LIN_FK_INV`.
- **Estado de `stg_clean_sales`:**
    - no início de cada execução, as linhas das faturas do lote são apagadas e as válidas voltam a entrar com `Pendente`;
    - depois da carga passam a `Carregada`;
    - uma linha rejeitada sai da tabela e fica registada em `err_invoice_lines`, por isso o estado `Rejeitada` deixa de ser usado. Retirar da descrição da tabela.
- **Consolidação:** é feita na consulta de origem do Data Flow da carga, como no exemplo das aulas (`COUNT` e `SUM` na origem). Para cada combinação de data, cliente, produto e empregado com linhas pendentes, somam-se todas as linhas dessa combinação, incluindo as já carregadas, para que a atualização de um facto não perca linhas anteriores.
- **Lookups às dimensões com SCD Tipo 2:**
    - usam o modo No cache, com a consulta alterada para procurar a versão em vigor na data da fatura (`row_effective_date <= data` e `row_expiration_date > data` ou nula);
    - os modos Full cache e Partial cache não servem, porque não escolhem a versão pela data;
    - diferença face ao exemplo das aulas, que usa a versão atual (`IsCurrent`). Justificar com a manutenção da história.
- **Chaves não encontradas:** os Lookups ignoram a falha e uma Derived Column põe a chave a 0 (membro "Não definido"). A venda é carregada em vez de rejeitada. O exemplo das aulas envia estas linhas para uma tabela DQP. Aqui seguiu-se o que o relatório já definia para os membros por omissão.
- **Factos existentes:** segue o padrão do exemplo das aulas. Um Lookup à `Fact_Sales` pela chave primária separa os novos (inseridos) dos existentes. Os existentes passam por um Conditional Split que compara as medidas e as chaves não primárias, e os que mudaram são atualizados com um OLE DB Command.
- **Remoção e recriação das FK:** o passo opcional do exemplo não foi usado, porque a carga respeita as FK (chaves a 0 em vez de nulas).
- **Valores em Euro:** o valor com IVA em Euro é a soma do valor sem IVA e do IVA convertidos, para não haver diferença de cêntimos entre as três medidas. O frete em Euro converte o frete da fatura com três casas decimais e reparte-o com a mesma regra do frete original.
- **Resultado com os dados atuais:**
    - 93 linhas, 37 faturas e 93 factos, sem consolidações nem rejeições;
    - quantidade total 315;
    - valor com IVA em Euro 48 358,43;
    - frete alocado 982,895, igual à soma do frete das faturas, já com a correção das duas faturas divergentes.

## Processos ETL (secção nova da parte 2)

Descrever cada package (Create SA, Create DM, Extract Master Data, Extract Sales, Load Dim\_\*, Load Fact_Exchange_Rate e Load Fact_Sales) com os componentes usados, a ordem na `main` e as consultas SQL.
