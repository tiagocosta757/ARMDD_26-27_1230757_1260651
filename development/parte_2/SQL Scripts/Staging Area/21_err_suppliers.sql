-- err_suppliers: Tabela de rejeição (secção 5.3)
-- Script idempotente: só cria o objeto se ainda não existir.
IF OBJECT_ID(N'dbo.err_suppliers', N'U') IS NULL
    CREATE TABLE [dbo].[err_suppliers]
    (
        [error_id]           INT IDENTITY(1,1) NOT NULL,                -- Identificador sequencial do registo de rejeição
        [number]             NUMERIC(10,0) NULL,                        -- Identificador do fornecedor na fonte
        [name]               VARCHAR(55) NULL,                          -- Nome do fornecedor recebido
        [phone]              VARCHAR(60) NULL,                          -- Contacto telefónico recebido
        [contact]            VARCHAR(30) NULL,                          -- Pessoa de contacto recebida
        [address]            VARCHAR(55) NULL,                          -- Morada recebida
        [city]               VARCHAR(43) NULL,                          -- Cidade recebida
        [zip_code]           VARCHAR(45) NULL,                          -- Código postal recebido
        [taxpayer_number]    VARCHAR(20) NULL,                          -- Número de contribuinte recebido
        [zone]               NUMERIC(5,0) NULL,                         -- Código de zona recebido
        [type]               VARCHAR(20) NULL,                          -- Tipo de fornecedor recebido
        [days_pay_invoices]  NUMERIC(3,0) NULL,                         -- Prazo de pagamento recebido
        [contact_position]   VARCHAR(15) NULL,                          -- Cargo do contacto recebido
        [email]              VARCHAR(45) NULL,                          -- Correio eletrónico recebido
        [nationality]        VARCHAR(20) NULL,                          -- Nacionalidade recebida
        [mobile]             VARCHAR(45) NULL,                          -- Telemóvel recebido
        [create_date]        DATE NULL,                                 -- Data de criação na fonte
        [create_time]        TIME(7) NULL,                              -- Hora de criação na fonte
        [last_update_date]   DATE NULL,                                 -- Data da última alteração na fonte
        [last_update_time]   TIME(7) NULL,                              -- Hora da última alteração na fonte
        [error_code]         VARCHAR(20) NOT NULL,                      -- Código da anomalia (ex.: SUP_NO_NAME, SUP_FK_ZONE)
        [error_description]  VARCHAR(255) NULL,                         -- Descrição do problema de qualidade que impediu a carga
        [rejected_at]        DATETIME NOT NULL CONSTRAINT [DF_err_suppliers_rejected_at] DEFAULT (GETDATE()),  -- Data e hora em que o registo foi rejeitado
        CONSTRAINT [PK_err_suppliers] PRIMARY KEY CLUSTERED ([error_id])
    );
