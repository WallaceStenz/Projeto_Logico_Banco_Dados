-- =========================================================================
-- PROJETO: Modelagem de Banco de Dados para E-commerce
-- ARQUIVO : 01_schema.sql
-- DESCRIÇÃO: Script de criação (DDL) do esquema lógico do banco de dados.
-- SGBD ALVO: MySQL 8.0+
-- =========================================================================

DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;

-- =========================================================================
-- 1. CLIENTE (superclasse) + PESSOA FÍSICA / PESSOA JURÍDICA (subclasses)
--    Refinamento: uma conta é PF OU PJ, nunca as duas ao mesmo tempo.
--    Modelagem: especialização total e exclusiva (EER) resolvida com
--    tabelas separadas por subtipo (1:1 identificando) + coluna
--    discriminadora "tipo_pessoa" + triggers que garantem a exclusividade.
-- =========================================================================
CREATE TABLE cliente (
    id_cliente      INT AUTO_INCREMENT PRIMARY KEY,
    tipo_pessoa     ENUM('PF', 'PJ') NOT NULL,
    nome            VARCHAR(150) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    telefone        VARCHAR(20),
    data_cadastro   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE pessoa_fisica (
    id_cliente      INT PRIMARY KEY,
    cpf             CHAR(11) NOT NULL UNIQUE,
    data_nascimento DATE NOT NULL,
    CONSTRAINT fk_pf_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pessoa_juridica (
    id_cliente          INT PRIMARY KEY,
    cnpj                CHAR(14) NOT NULL UNIQUE,
    razao_social        VARCHAR(150) NOT NULL,
    inscricao_estadual  VARCHAR(20),
    CONSTRAINT fk_pj_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

DELIMITER $$

-- Garante que só é possível inserir em pessoa_fisica quando o cliente for PF
-- e que o mesmo cliente não exista em pessoa_juridica (exclusividade).
CREATE TRIGGER trg_pf_before_insert
BEFORE INSERT ON pessoa_fisica
FOR EACH ROW
BEGIN
    DECLARE v_tipo ENUM('PF','PJ');
    DECLARE v_existe_pj INT;

    SELECT tipo_pessoa INTO v_tipo FROM cliente WHERE id_cliente = NEW.id_cliente;
    SELECT COUNT(*) INTO v_existe_pj FROM pessoa_juridica WHERE id_cliente = NEW.id_cliente;

    IF v_tipo IS NULL OR v_tipo <> 'PF' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cliente não está classificado como PF em "cliente.tipo_pessoa".';
    END IF;

    IF v_existe_pj > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cliente já possui cadastro como Pessoa Jurídica. PF e PJ são exclusivos.';
    END IF;
END$$

-- Garante que só é possível inserir em pessoa_juridica quando o cliente for PJ
-- e que o mesmo cliente não exista em pessoa_fisica (exclusividade).
CREATE TRIGGER trg_pj_before_insert
BEFORE INSERT ON pessoa_juridica
FOR EACH ROW
BEGIN
    DECLARE v_tipo ENUM('PF','PJ');
    DECLARE v_existe_pf INT;

    SELECT tipo_pessoa INTO v_tipo FROM cliente WHERE id_cliente = NEW.id_cliente;
    SELECT COUNT(*) INTO v_existe_pf FROM pessoa_fisica WHERE id_cliente = NEW.id_cliente;

    IF v_tipo IS NULL OR v_tipo <> 'PJ' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cliente não está classificado como PJ em "cliente.tipo_pessoa".';
    END IF;

    IF v_existe_pf > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cliente já possui cadastro como Pessoa Física. PF e PJ são exclusivos.';
    END IF;
END$$

DELIMITER ;

-- =========================================================================
-- 2. ENDEREÇO (1:N com cliente — um cliente pode ter vários endereços)
-- =========================================================================
CREATE TABLE endereco (
    id_endereco     INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente      INT NOT NULL,
    tipo_endereco   ENUM('ENTREGA', 'COBRANCA') NOT NULL DEFAULT 'ENTREGA',
    logradouro      VARCHAR(150) NOT NULL,
    numero          VARCHAR(10) NOT NULL,
    complemento     VARCHAR(60),
    bairro          VARCHAR(80) NOT NULL,
    cidade          VARCHAR(80) NOT NULL,
    estado          CHAR(2) NOT NULL,
    cep             CHAR(8) NOT NULL,
    CONSTRAINT fk_endereco_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================================================
-- 3. FORMAS DE PAGAMENTO
--    Refinamento: um cliente pode cadastrar mais de uma forma de pagamento.
--    Modelagem: relacionamento N:N entre cliente e forma_pagamento,
--    resolvido pela tabela associativa "cliente_pagamento", que guarda
--    os dados específicos daquele cadastro (ex.: últimos dígitos do cartão).
-- =========================================================================
CREATE TABLE forma_pagamento (
    id_forma_pagamento  INT AUTO_INCREMENT PRIMARY KEY,
    descricao           VARCHAR(50) NOT NULL UNIQUE
    -- Ex.: 'Cartão de Crédito', 'Cartão de Débito', 'Boleto', 'Pix'
) ENGINE=InnoDB;

CREATE TABLE cliente_pagamento (
    id_cliente_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente           INT NOT NULL,
    id_forma_pagamento   INT NOT NULL,
    detalhe              VARCHAR(100),   -- ex.: "Cartão final 1234" ou chave Pix
    principal            BOOLEAN NOT NULL DEFAULT FALSE,
    data_cadastro        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_clipag_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_clipag_forma FOREIGN KEY (id_forma_pagamento)
        REFERENCES forma_pagamento (id_forma_pagamento)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================================================
-- 4. VENDEDOR e FORNECEDOR
--    Ambos guardam CPF/CNPJ, o que permite responder se um vendedor
--    também atua como fornecedor (comparando o documento).
-- =========================================================================
CREATE TABLE vendedor (
    id_vendedor     INT AUTO_INCREMENT PRIMARY KEY,
    nome            VARCHAR(150) NOT NULL,
    documento       VARCHAR(14) NOT NULL UNIQUE,  -- CPF ou CNPJ
    email           VARCHAR(150) NOT NULL UNIQUE,
    telefone        VARCHAR(20),
    data_cadastro   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE fornecedor (
    id_fornecedor   INT AUTO_INCREMENT PRIMARY KEY,
    nome            VARCHAR(150) NOT NULL,
    documento       VARCHAR(14) NOT NULL UNIQUE,  -- CPF ou CNPJ
    email           VARCHAR(150) NOT NULL UNIQUE,
    telefone        VARCHAR(20)
) ENGINE=InnoDB;

-- =========================================================================
-- 5. PRODUTO, relação N:N com FORNECEDOR (um produto pode ter vários
--    fornecedores e um fornecedor pode fornecer vários produtos) e
--    ESTOQUE (1:1 com produto).
-- =========================================================================
CREATE TABLE produto (
    id_produto      INT AUTO_INCREMENT PRIMARY KEY,
    id_vendedor     INT NOT NULL,
    nome            VARCHAR(150) NOT NULL,
    descricao       VARCHAR(255),
    categoria       VARCHAR(60) NOT NULL,
    preco           DECIMAL(10,2) NOT NULL CHECK (preco >= 0),
    CONSTRAINT fk_produto_vendedor FOREIGN KEY (id_vendedor)
        REFERENCES vendedor (id_vendedor)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE produto_fornecedor (
    id_produto          INT NOT NULL,
    id_fornecedor       INT NOT NULL,
    preco_fornecimento  DECIMAL(10,2) NOT NULL CHECK (preco_fornecimento >= 0),
    PRIMARY KEY (id_produto, id_fornecedor),
    CONSTRAINT fk_prodforn_produto FOREIGN KEY (id_produto)
        REFERENCES produto (id_produto)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_prodforn_fornecedor FOREIGN KEY (id_fornecedor)
        REFERENCES fornecedor (id_fornecedor)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE estoque (
    id_estoque      INT AUTO_INCREMENT PRIMARY KEY,
    id_produto      INT NOT NULL UNIQUE,
    quantidade      INT NOT NULL DEFAULT 0 CHECK (quantidade >= 0),
    deposito        VARCHAR(80) NOT NULL DEFAULT 'Depósito Central',
    CONSTRAINT fk_estoque_produto FOREIGN KEY (id_produto)
        REFERENCES produto (id_produto)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================================================
-- 6. PEDIDO e ITEM_PEDIDO (relacionamento N:N entre pedido e produto,
--    resolvido pela tabela associativa item_pedido).
-- =========================================================================
CREATE TABLE pedido (
    id_pedido            INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente            INT NOT NULL,
    id_vendedor            INT NOT NULL,
    id_cliente_pagamento  INT NOT NULL,
    data_pedido           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_pedido         ENUM('AGUARDANDO_PAGAMENTO','PAGO','EM_SEPARACAO',
                                'ENVIADO','ENTREGUE','CANCELADO')
                           NOT NULL DEFAULT 'AGUARDANDO_PAGAMENTO',
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_vendedor FOREIGN KEY (id_vendedor)
        REFERENCES vendedor (id_vendedor)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_pagamento FOREIGN KEY (id_cliente_pagamento)
        REFERENCES cliente_pagamento (id_cliente_pagamento)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE item_pedido (
    id_pedido       INT NOT NULL,
    id_produto      INT NOT NULL,
    quantidade      INT NOT NULL CHECK (quantidade > 0),
    preco_unitario  DECIMAL(10,2) NOT NULL CHECK (preco_unitario >= 0),
    desconto        DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (desconto >= 0),
    PRIMARY KEY (id_pedido, id_produto),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto)
        REFERENCES produto (id_produto)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================================================
-- 7. ENTREGA
--    Refinamento: possui status e código de rastreio. Relação 1:1 com
--    pedido (cada pedido gera uma única entrega).
-- =========================================================================
CREATE TABLE entrega (
    id_entrega              INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido               INT NOT NULL UNIQUE,
    transportadora           VARCHAR(100) NOT NULL,
    codigo_rastreio          VARCHAR(30) UNIQUE,
    status_entrega           ENUM('AGUARDANDO_ENVIO','EM_TRANSITO',
                                   'SAIU_PARA_ENTREGA','ENTREGUE',
                                   'EXTRAVIADA','DEVOLVIDA')
                              NOT NULL DEFAULT 'AGUARDANDO_ENVIO',
    data_envio               DATETIME,
    data_entrega_prevista    DATE,
    data_entrega_realizada   DATETIME,
    CONSTRAINT fk_entrega_pedido FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;
