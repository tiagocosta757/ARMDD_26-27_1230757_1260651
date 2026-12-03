-- stg_suppliers: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_suppliers', N'U') IS NULL
    CREATE TABLE [dbo].[stg_suppliers]
    (
        [number]             NUMERIC(10,0) NOT NULL,                    -- Identificador do fornecedor na fonte
        [name]               VARCHAR(55) NULL,                          -- Nome do fornecedor
        [phone]              VARCHAR(60) NULL,                          -- Contacto telefónico fixo
        [contact]            VARCHAR(30) NULL,                          -- Nome da pessoa de contacto
        [address]            VARCHAR(55) NULL,                          -- Morada do fornecedor
        [city]               VARCHAR(43) NULL,                          -- Cidade do fornecedor
        [zip_code]           VARCHAR(45) NULL,                          -- Código postal e designação postal
        [taxpayer_number]    VARCHAR(20) NULL,                          -- Número de contribuinte
        [zone]               NUMERIC(5,0) NULL,                         -- Código da zona geográfica
        [type]               VARCHAR(20) NULL,                          -- Tipo de fornecedor
        [days_pay_invoices]  NUMERIC(3,0) NULL,                         -- Prazo de pagamento acordado em dias
        [contact_position]   VARCHAR(15) NULL,                          -- Cargo da pessoa de contacto
        [email]              VARCHAR(45) NULL,                          -- Endereço de correio eletrónico
        [nationality]        VARCHAR(20) NULL,                          -- Nacionalidade do fornecedor
        [mobile]             VARCHAR(45) NULL,                          -- Contacto de telemóvel
        [create_date]        DATE NULL,                                 -- Data de criação do registo na fonte
        [create_time]        TIME(7) NULL,                              -- Hora de criação do registo na fonte
        [last_update_date]   DATE NULL,                                 -- Data da última alteração do registo na fonte
        [last_update_time]   TIME(7) NULL,                              -- Hora da última alteração do registo na fonte
        [extracted_at]       DATETIME NOT NULL CONSTRAINT [DF_stg_suppliers_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_suppliers] PRIMARY KEY CLUSTERED ([number])
    );
