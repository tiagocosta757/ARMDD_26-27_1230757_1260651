-- stg_customers: Tabela de extração (secção 5.1 do relatório)
-- Sem chaves estrangeiras: a integridade referencial é validada pelo ETL, que desvia os registos órfãos para as tabelas err_*.
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.stg_customers', N'U') IS NULL
    CREATE TABLE [dbo].[stg_customers]
    (
        [number]             NUMERIC(10,0) NOT NULL,                    -- Identificador do cliente na fonte
        [name]               VARCHAR(55) NULL,                          -- Nome do cliente
        [taxpayer_number]    VARCHAR(20) NULL,                          -- Número de contribuinte
        [phone]              VARCHAR(60) NULL,                          -- Contacto telefónico fixo
        [mobile]             VARCHAR(45) NULL,                          -- Contacto de telemóvel
        [contact]            VARCHAR(30) NULL,                          -- Nome da pessoa de contacto
        [email]              VARCHAR(45) NULL,                          -- Endereço de correio eletrónico
        [address]            VARCHAR(55) NULL,                          -- Morada do cliente
        [clity]              VARCHAR(43) NULL,                          -- Localidade registada na fonte
        [zip_code]           VARCHAR(45) NULL,                          -- Código postal e designação postal
        [zone]               NUMERIC(5,0) NULL,                         -- Código da zona geográfica
        [type]               VARCHAR(20) NULL,                          -- Tipo de cliente
        [seller]             NUMERIC(4,0) NULL,                         -- Código do vendedor atribuído ao cliente
        [days_pay_invoices]  NUMERIC(3,0) NULL,                         -- Prazo de pagamento acordado em dias
        [BBAN]               VARCHAR(28) NULL,                          -- Identificação bancária
        [segment]            VARCHAR(25) NULL,                          -- Segmento comercial do cliente
        [create_date]        DATE NULL,                                 -- Data de criação do registo na fonte
        [create_time]        TIME(7) NULL,                              -- Hora de criação do registo na fonte
        [last_update_date]   DATE NULL,                                 -- Data da última alteração do registo na fonte
        [last_update_time]   TIME(7) NULL,                              -- Hora da última alteração do registo na fonte
        [extracted_at]       DATETIME NOT NULL CONSTRAINT [DF_stg_customers_extracted_at] DEFAULT (GETDATE()),  -- Data e hora de extração para a staging area
        CONSTRAINT [PK_stg_customers] PRIMARY KEY CLUSTERED ([number])
    );
