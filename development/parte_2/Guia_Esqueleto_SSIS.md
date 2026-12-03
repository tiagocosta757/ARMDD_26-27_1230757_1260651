# Guia: esqueleto do projeto SSIS

Este guia cobre a montagem inicial do projeto (secções 1 a 5, feitas só por 1230757) e a construção dos packages `Create SA` (1260651) e `Create DM` (1230757), na secção 6. O objetivo é que, no fim, a `main` corra do princípio ao fim e crie as duas bases de dados com todas as tabelas.

## 0. Antes de começar

- Os dois elementos têm de usar a mesma versão do Visual Studio e da extensão SQL Server Integration Services Projects, e o mesmo SQL Server. O exemplo do professor foi feito com Visual Studio 2026 e SQL Server 2025.
- A base de dados `MoreRhythm` tem de estar anexada ao SQL Server local (ver `development/data/Instruções.txt`).
- Fazer `git pull` antes de começar.

## 1. Criar o projeto

1. No Visual Studio: File > New > Project > Integration Services Project.
2. Project name: `MoreRhythm_ETL`. Location: `<repositório>\development\parte_2`. Deixar desmarcada a opção "Place solution and project in the same directory".

   Fica assim:
   ```
   development/parte_2/MoreRhythm_ETL/MoreRhythm_ETL.slnx
   development/parte_2/MoreRhythm_ETL/MoreRhythm_ETL/MoreRhythm_ETL.dtproj
   ```
3. Clique direito no projeto > Properties:
   - Configuration Properties > General > TargetServerVersion: a versão do SQL Server que os dois usam.
   - Common Properties > Security > ProtectionLevel: `DontSaveSensitive`. Como as ligações usam autenticação Windows, não há dados sensíveis a guardar, e assim o projeto abre sem erros de desencriptação no computador do outro elemento.
4. Parâmetros: fechar a solução, copiar `development/parte_2/Project.params.template` por cima de `MoreRhythm_ETL/MoreRhythm_ETL/Project.params`, ajustar o `PackagePath` à pasta `development\parte_2` local e voltar a abrir. Confirmar em Project.params que aparecem os seis parâmetros.
5. Em Solution Explorer, renomear `Package.dtsx` para `main.dtsx`.

## 2. Project connections

Criam-se no `main.dtsx`, no painel Connection Managers (em baixo), e convertem-se em project connections. Depois de convertidas aparecem em Solution Explorer, na pasta Connection Managers, e ficam disponíveis em todos os packages.

| Ligação | Tipo | Base de dados ao criar | Expressões |
|---|---|---|---|
| Source | OLE DB | MoreRhythm | ServerName = `@[$Project::SourceServerName]`, InitialCatalog = `@[$Project::SourceDBName]` |
| master | ADO.NET | master | ServerName = `@[$Project::ServerName]` |
| Staging Area | OLE DB | master (provisório) | ServerName = `@[$Project::ServerName]`, InitialCatalog = `@[$Project::StagingAreaDBName]` |
| Data Mart | OLE DB | master (provisório) | ServerName = `@[$Project::ServerName]`, InitialCatalog = `@[$Project::DataMartDBName]` |

Para cada uma:

1. Clique direito no painel > New OLE DB Connection (ou New ADO.NET Connection, no caso de `master`) > New...
2. OLE DB: Provider "Microsoft OLE DB Driver for SQL Server". ADO.NET: ".Net Providers\SqlClient Data Provider".
3. Server name `(local)`, Windows Authentication, e a base de dados indicada na tabela > OK.
4. Renomear a ligação (F2) com o nome da tabela.
5. Clique direito > Convert to Project Connection.
6. Com a ligação selecionada, abrir Properties (F4) > Expressions > ... e acrescentar as expressões da tabela.

A ligação `master` é ADO.NET porque o Execute SQL Task, com ADO.NET, aceita parâmetros com nome (`@DBName`), que é como o nome da base de dados chega ao `CREATE DATABASE`. A Staging Area e o Data Mart são criados apontando para `master` porque as bases de dados ainda não existem. As expressões substituem o valor quando o projeto corre.

## 3. Packages vazios

Em Solution Explorer > SSIS Packages > clique direito > New SSIS Package, e renomear (F2). Os nomes têm de ser exatamente estes:

| Package | Responsável |
|---|---|
| Create SA.dtsx | 1260651 |
| Create DM.dtsx | 1230757 |
| Extract Master Data.dtsx | 1260651 |
| Extract Sales.dtsx | 1230757 |
| Load Dim_Date.dtsx | 1230757 |
| Load Dim_Currency.dtsx | 1260651 |
| Load Dim_Employee.dtsx | 1260651 |
| Load Dim_Supplier.dtsx | 1260651 |
| Load Dim_Product.dtsx | 1260651 |
| Load Dim_Customer.dtsx | 1230757 |
| Load Fact_Exchange_Rate.dtsx | 1260651 |
| Load Fact_Sales.dtsx | 1230757 |

Em cada package, clicar numa zona vazia do Control Flow e confirmar em Properties que ProtectionLevel é `DontSaveSensitive`.

## 4. Montar a main

1. Arrastar da SSIS Toolbox um Execute Package Task por package (doze ao todo).
2. Em cada um, fazer duplo clique:
   - Página Package: ReferenceType = Project Reference e PackageNameFromProjectReference = o package respetivo.
   - Página General: Name = nome do package sem `.dtsx`.
3. Ligar as tarefas em cadeia, com a seta verde (Success), por esta ordem:

```
Create SA → Create DM → Extract Master Data → Extract Sales → Load Dim_Date → Load Dim_Currency
→ Load Dim_Employee → Load Dim_Supplier → Load Dim_Product → Load Dim_Customer
→ Load Fact_Exchange_Rate → Load Fact_Sales
```

A ordem tem estas razões:
- A extração vem antes das cargas.
- A `Dim_Date` é gerada depois da extração porque o intervalo de datas sai das faturas e das taxas de câmbio.
- `Dim_Employee` vem antes de `Dim_Customer` porque o vendedor atribuído ao cliente é resolvido a partir dos empregados.
- As dimensões vêm todas antes das tabelas de factos.

4. Testar com F5 sobre a `main`. Com os packages vazios, todas as tarefas devem ficar a verde.

A partir daqui a `main` e a lista de packages ficam congeladas.

## 5. Primeiro commit

`git status` deve mostrar apenas:
- `MoreRhythm_ETL.slnx`;
- `MoreRhythm_ETL.dtproj`;
- os treze `.dtsx`;
- os quatro `.conmgr`.

Não podem aparecer `Project.params`, `*.dtproj.user`, `bin/`, `obj/` nem `.vs/`.

```
git add development/parte_2/MoreRhythm_ETL
git commit -m "Criar esqueleto do projeto SSIS: main, packages vazios e project connections"
git push
```

O outro elemento faz:

1. `git pull`.
2. Copiar `Project.params.template` para `MoreRhythm_ETL/MoreRhythm_ETL/Project.params` e ajustar o `PackagePath`.
3. Abrir o `.slnx`.

Se o Visual Studio alterar o `.dtproj` ao abrir, e ele aparecer como modificado em `git status`, descartar a alteração com `git restore`. Só o responsável pela `main` faz commit desse ficheiro.

## 6. Create SA e Create DM

Os dois packages são iguais. Muda apenas a base de dados, a pasta de scripts e a ligação. Os valores do `Create DM` estão entre parênteses.

1. **Variável**: SSIS > Variables > Add Variable, com Name `ScriptFile` e Data type `String`.
2. **Execute SQL Task "Create Staging Area Database"** ("Create Data Mart Database"):
   - ConnectionType: ADO.NET.
   - Connection: `master`.
   - SQLSourceType: Direct input.
   - SQLStatement:
     ```sql
     EXEC('IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = ''' + @DBName + ''') CREATE DATABASE [' + @DBName + ']')
     ```
   - Parameter Mapping > Add: Variable Name `$Project::StagingAreaDBName` (`$Project::DataMartDBName`), Direction Input, Data Type String, Parameter Name `@DBName`, Parameter Size -1.
3. **Foreach Loop Container "Foreach SA Script"** ("Foreach DM Script"):
   - Página Collection: Enumerator Foreach File Enumerator, Files `*.sql`, Retrieve file name Fully qualified.
   - Ainda na página Collection, em Expressions: Directory = `@[$Project::PackagePath] + "\\SQL Scripts\\Staging Area"` (`"\\SQL Scripts\\Data Mart"`).
   - Página Variable Mappings: `User::ScriptFile`, Index 0.
4. **Dentro do Foreach, Execute SQL Task "Execute SA Script"** ("Execute DM Script"):
   - ConnectionType: OLE DB.
   - Connection: `Staging Area` (`Data Mart`).
   - SQLSourceType: File connection.
   - FileConnection: New connection, Usage type Existing file, escolher um dos `.sql` da pasta, e renomear a ligação para `SA Script` (`DM Script`).
   - Nas Properties da ligação `SA Script`, em Expressions: ConnectionString = `@[User::ScriptFile]`.
   - DelayValidation = True nesta tarefa e no Foreach. Na primeira execução a base de dados ainda não existe quando o package é validado.
5. **Seta verde** de "Create ... Database" para o Foreach.

Os scripts correm por ordem alfabética, por isso têm prefixo numérico. Na Data Mart as dimensões são criadas antes das tabelas de factos, que dependem delas.

### Verificação

- Correr o `Create SA` sozinho. No SSMS, a `MoreRhythm_SA` deve ter 25 tabelas, e `etl_extraction_control` deve ter 7 linhas.
- Correr o `Create DM` sozinho. A `MoreRhythm_DM` deve ter:
  - 8 tabelas;
  - o procedimento `usp_load_dim_date`;
  - uma linha com chave 0 em cada dimensão.
- Correr os dois uma segunda vez. Não pode dar erro nem alterar nada.
- Opcional, para ver os feriados:
  ```sql
  EXEC dbo.usp_load_dim_date '2025-01-01', '2025-12-31';
  SELECT full_date, day_of_week, holiday_name FROM dbo.Dim_Date WHERE is_holiday = 1;  -- 13 linhas
  ```

Os scripts estão em UTF-8 com BOM. Se forem editados no SSMS, gravar com File > Save As > Save with Encoding > "Unicode (UTF-8 with signature)". Caso contrário, os acentos dos valores por omissão ficam corrompidos.
