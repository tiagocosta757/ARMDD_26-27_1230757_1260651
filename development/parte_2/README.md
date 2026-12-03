# Parte 2: implementação do data mart

Entrega: 13 de dezembro de 2026, 23h59, no Moodle, num único ficheiro `1230757_1260651.zip` (relatório final + Integration Services Project).

## Estrutura

```
development/parte_2/
├── MoreRhythm_ETL/            solução e projeto SSIS (criados no Visual Studio)
├── SQL Scripts/
│   ├── Staging Area/          criação das tabelas da staging area (executados pelo package Create SA)
│   └── Data Mart/             criação das dimensões, tabelas de factos e procedimento da Dim_Date (Create DM)
├── Files/                     ficheiros externos (CSV de moedas e taxas de câmbio)
├── PowerBI/                   ficheiro .pbix com as 20 análises
├── Relatorio/                 relatório final
├── Project.params.template    modelo dos parâmetros do projeto
└── Guia_Esqueleto_SSIS.md     passos para montar o projeto e os packages Create SA e Create DM
```

Os caminhos usados nos packages são sempre construídos a partir do parâmetro `PackagePath`, que aponta para esta pasta (`development/parte_2`). Não há caminhos absolutos nos componentes.

## Parâmetros do projeto

| Parâmetro | Valor por omissão | Uso |
|---|---|---|
| SourceServerName | (local) | Servidor do sistema operacional |
| SourceDBName | MoreRhythm | Base de dados do sistema operacional |
| ServerName | (local) | Servidor da staging area e do data mart |
| StagingAreaDBName | MoreRhythm_SA | Base de dados da staging area |
| DataMartDBName | MoreRhythm_DM | Base de dados do data mart |
| PackagePath | (pasta local) | Pasta `development/parte_2` |

Cada elemento copia `Project.params.template` para `MoreRhythm_ETL/MoreRhythm_ETL/Project.params` e ajusta os valores à sua máquina. O `Project.params` está no `.gitignore`.

## Packages e responsáveis

| Package | Função | Responsável |
|---|---|---|
| main | Orquestração (Execute Package Task) e project connections | 1230757 |
| Create SA | Cria MoreRhythm_SA e executa `SQL Scripts/Staging Area` | 1260651 |
| Create DM | Cria MoreRhythm_DM e executa `SQL Scripts/Data Mart` | 1230757 |
| Extract Master Data | products, families, categories, suplliers, employees, zones e CSV de moedas e câmbios → stg_* | 1260651 |
| Extract Sales | invoices, invoices_lines e customers → stg_* (incremental) | 1230757 |
| Load Dim_Date | Geração da dimensão com `usp_load_dim_date`, incluindo feriados | 1230757 |
| Load Dim_Currency | Normalização para código ISO | 1260651 |
| Load Dim_Employee | Resolução da chefia e SCD | 1260651 |
| Load Dim_Supplier | Limpeza e SCD | 1260651 |
| Load Dim_Product | Limpeza, correção do fator de escala e SCD | 1260651 |
| Load Dim_Customer | Limpeza, deduplicação de clientes e SCD | 1230757 |
| Load Fact_Exchange_Rate | Carregamento das taxas de câmbio | 1260651 |
| Load Fact_Sales | Alocação do frete, conversão para Euro, surrogate key pipeline, consolidação, inserção e atualização | 1230757 |

Cada package Load tem dois Data Flows: `stg_*` → `stg_clean_*` / `err_*`, e `stg_clean_*` → data mart.

Ordem de execução na `main` (cadeia sequencial):

```
Create SA → Create DM → Extract Master Data → Extract Sales → Load Dim_Date → Load Dim_Currency
→ Load Dim_Employee → Load Dim_Supplier → Load Dim_Product → Load Dim_Customer
→ Load Fact_Exchange_Rate → Load Fact_Sales
```

## Scripts SQL

- Todos os scripts são idempotentes: só criam o que ainda não existe, pelo que correm em todas as execuções da `main` sem apagar dados. Nenhum script faz `DROP` ou `TRUNCATE`.
- Correm por ordem alfabética, daí o prefixo numérico.
- A staging area não tem chaves estrangeiras. A extração é incremental, e uma linha de fatura alterada pode chegar sem o respetivo cabeçalho. A integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas `err_*`.
- `etl_extraction_control` guarda, por tabela de origem, a data e hora mais recente já extraída, que serve de filtro à extração incremental.
- Cada dimensão inclui o membro por omissão com chave 0.
- O procedimento `usp_load_dim_date` gera a `Dim_Date` para anos completos, incluindo os feriados nacionais, e só insere as datas que ainda não existem.
- Codificação UTF-8 com BOM. Ao editar no SSMS, gravar com "Unicode (UTF-8 with signature)".

## Regras de colaboração

- Cada package tem um único responsável, que é o único a alterá-lo. Assim não há conflitos em ficheiros `.dtsx`, cujo merge pode danificar o XML.
- O `main.dtsx`, a lista de packages e o `.dtproj` são criados no início e não voltam a ser alterados. Se for preciso, só o responsável pela `main` o faz.
- Ligações usadas em mais do que um package ficam como project connections.
- Os scripts SQL são texto simples. Conflitos nestes ficheiros resolvem-se por merge normal.
- Fazer pull antes de começar a trabalhar e commits pequenos e frequentes, com mensagens que descrevam a alteração. A avaliação tem em conta o contributo individual de cada elemento, com base nos commits.
