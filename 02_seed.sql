-- =========================================================================
-- PROJETO: Modelagem de Banco de Dados para E-commerce
-- ARQUIVO : 02_seed.sql
-- DESCRIÇÃO: Persistência de dados de teste para validação do esquema.
-- =========================================================================

USE ecommerce_db;

-- ---------------------------------------------------------------
-- Clientes (PF e PJ)
-- ---------------------------------------------------------------
INSERT INTO cliente (tipo_pessoa, nome, email, telefone) VALUES
('PF', 'Ana Beatriz Souza',      'ana.souza@email.com',      '11988887777'),
('PF', 'Carlos Eduardo Lima',    'carlos.lima@email.com',    '21977776666'),
('PF', 'Mariana Ferreira Costa', 'mariana.costa@email.com',  '31966665555'),
('PJ', 'Comercial Silva Ltda',   'contato@silvacomercial.com', '1133334444'),
('PJ', 'Tech Distribuidora S.A.','contato@techdistribuidora.com', '1144445555'),
('PF', 'João Pedro Almeida',     'joao.almeida@email.com',   '41955554444');

INSERT INTO pessoa_fisica (id_cliente, cpf, data_nascimento) VALUES
(1, '11122233344', '1992-05-14'),
(2, '22233344455', '1988-11-02'),
(3, '33344455566', '1999-01-23'),
(6, '44455566677', '1975-07-30');

INSERT INTO pessoa_juridica (id_cliente, cnpj, razao_social, inscricao_estadual) VALUES
(4, '11222333000144', 'Comercial Silva Ltda',    '123456789'),
(5, '22333444000155', 'Tech Distribuidora S.A.', '987654321');

-- ---------------------------------------------------------------
-- Endereços
-- ---------------------------------------------------------------
INSERT INTO endereco (id_cliente, tipo_endereco, logradouro, numero, complemento, bairro, cidade, estado, cep) VALUES
(1, 'ENTREGA',  'Rua das Flores', '120', 'Apto 32', 'Jardim América', 'São Paulo',      'SP', '01234000'),
(2, 'ENTREGA',  'Av. Atlântica',  '900', NULL,      'Copacabana',     'Rio de Janeiro', 'RJ', '22010000'),
(3, 'ENTREGA',  'Rua Bahia',      '45',  NULL,      'Savassi',        'Belo Horizonte', 'MG', '30130000'),
(4, 'COBRANCA', 'Av. Paulista',   '1500','Sala 10', 'Bela Vista',     'São Paulo',      'SP', '01310000'),
(5, 'ENTREGA',  'Rua XV de Novembro', '300', NULL,  'Centro',         'Curitiba',       'PR', '80020000'),
(6, 'ENTREGA',  'Rua das Palmeiras', '78', NULL,    'Batel',          'Curitiba',       'PR', '80240000');

-- ---------------------------------------------------------------
-- Formas de pagamento (catálogo) e cadastro por cliente (N:N)
-- ---------------------------------------------------------------
INSERT INTO forma_pagamento (descricao) VALUES
('Cartão de Crédito'), ('Cartão de Débito'), ('Boleto'), ('Pix');

-- Ana possui 2 formas de pagamento cadastradas
INSERT INTO cliente_pagamento (id_cliente, id_forma_pagamento, detalhe, principal) VALUES
(1, 1, 'Cartão final 4321', TRUE),
(1, 4, 'chave-pix: ana.souza@email.com', FALSE),
(2, 3, 'Boleto bancário', TRUE),
(3, 1, 'Cartão final 9987', TRUE),
(3, 2, 'Cartão débito final 1122', FALSE),
(4, 1, 'Cartão corporativo final 5566', TRUE),
(5, 3, 'Boleto bancário', TRUE),
(6, 4, 'chave-pix: 44455566677', TRUE);

-- ---------------------------------------------------------------
-- Vendedores e Fornecedores
-- Observação: "Tech Distribuidora Fornecimentos" atua como VENDEDOR
-- e também como FORNECEDOR (mesmo documento/CNPJ), propositalmente,
-- para exemplificar a query "Algum vendedor também é fornecedor?"
-- ---------------------------------------------------------------
INSERT INTO vendedor (nome, documento, email, telefone) VALUES
('Loja Oficial Eletrônicos Brasil', '11555666000177', 'vendas@eletronicosbr.com', '1122223333'),
('Casa & Cia Utilidades',           '22666777000188', 'vendas@casaecia.com',       '2133334444'),
('Tech Distribuidora Fornecimentos','33777888000199', 'vendas@techdistrib.com',    '3144445555');

INSERT INTO fornecedor (nome, documento, email, telefone) VALUES
('Fornecedora Nacional de Peças',      '44888999000100', 'contato@fornacional.com', '1155556666'),
('Importadora Global Tech',            '55999000000111', 'contato@globaltech.com',  '1166667777'),
('Tech Distribuidora Fornecimentos',   '33777888000199', 'suprimentos@techdistrib.com', '3144445555');

-- ---------------------------------------------------------------
-- Produtos
-- ---------------------------------------------------------------
INSERT INTO produto (id_vendedor, nome, descricao, categoria, preco) VALUES
(1, 'Smartphone Galaxy X200',   'Smartphone 128GB, câmera tripla', 'Eletrônicos', 2499.90),
(1, 'Fone de Ouvido Bluetooth', 'Fone sem fio com cancelamento de ruído', 'Eletrônicos', 349.90),
(1, 'Notebook UltraSlim 14"',   'Notebook 16GB RAM, SSD 512GB', 'Eletrônicos', 4599.00),
(2, 'Jogo de Panelas Antiaderente', 'Kit com 5 peças', 'Casa', 289.90),
(2, 'Aspirador de Pó Robô',     'Aspirador inteligente com mapeamento', 'Casa', 1299.00),
(3, 'Cabo USB-C 2m',            'Cabo reforçado para carregamento rápido', 'Acessórios', 39.90),
(3, 'Carregador Portátil 20000mAh', 'Power bank de alta capacidade', 'Acessórios', 149.90);

-- ---------------------------------------------------------------
-- Relação Produto x Fornecedor (N:N)
-- ---------------------------------------------------------------
INSERT INTO produto_fornecedor (id_produto, id_fornecedor, preco_fornecimento) VALUES
(1, 2, 1899.00),
(2, 2, 220.00),
(3, 2, 3500.00),
(4, 1, 180.00),
(5, 1, 950.00),
(6, 3, 15.00),
(7, 3, 95.00),
(6, 1, 17.50);   -- mesmo produto fornecido por mais de um fornecedor

-- ---------------------------------------------------------------
-- Estoque
-- ---------------------------------------------------------------
INSERT INTO estoque (id_produto, quantidade, deposito) VALUES
(1, 50,  'Depósito São Paulo'),
(2, 120, 'Depósito São Paulo'),
(3, 15,  'Depósito São Paulo'),
(4, 80,  'Depósito Rio de Janeiro'),
(5, 25,  'Depósito Rio de Janeiro'),
(6, 300, 'Depósito Curitiba'),
(7, 60,  'Depósito Curitiba');

-- ---------------------------------------------------------------
-- Pedidos e Itens de Pedido
-- ---------------------------------------------------------------
INSERT INTO pedido (id_cliente, id_vendedor, id_cliente_pagamento, data_pedido, status_pedido) VALUES
(1, 1, 1, '2026-05-02 10:15:00', 'ENTREGUE'),
(1, 3, 2, '2026-06-10 14:30:00', 'ENVIADO'),
(2, 2, 3, '2026-06-15 09:00:00', 'ENTREGUE'),
(3, 1, 4, '2026-06-20 18:45:00', 'PAGO'),
(3, 3, 5, '2026-07-01 11:20:00', 'EM_SEPARACAO'),
(4, 1, 6, '2026-07-05 16:00:00', 'ENTREGUE'),
(5, 2, 7, '2026-07-10 08:30:00', 'CANCELADO'),
(6, 3, 8, '2026-07-15 13:10:00', 'PAGO');

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario, desconto) VALUES
(1, 1, 1, 2499.90, 100.00),
(1, 2, 2, 349.90,  0.00),
(2, 6, 3, 39.90,   0.00),
(2, 7, 1, 149.90,  10.00),
(3, 4, 1, 289.90,  0.00),
(4, 1, 1, 2499.90, 0.00),
(4, 3, 1, 4599.00, 200.00),
(5, 6, 5, 39.90,   5.00),
(6, 2, 3, 349.90,  20.00),
(7, 5, 1, 1299.00, 0.00),
(8, 6, 10, 39.90,  15.00),
(8, 7, 2, 149.90,  0.00);

-- ---------------------------------------------------------------
-- Entregas (status + código de rastreio)
-- ---------------------------------------------------------------
INSERT INTO entrega (id_pedido, transportadora, codigo_rastreio, status_entrega, data_envio, data_entrega_prevista, data_entrega_realizada) VALUES
(1, 'Transportadora Rápida',   'BR123456789SP', 'ENTREGUE',      '2026-05-03 08:00:00', '2026-05-08', '2026-05-07 17:20:00'),
(2, 'Correios Express',        'BR987654321RJ', 'EM_TRANSITO',   '2026-06-11 09:00:00', '2026-06-18', NULL),
(3, 'Transportadora Rápida',   'BR112233445RJ', 'ENTREGUE',      '2026-06-16 07:30:00', '2026-06-22', '2026-06-20 15:10:00'),
(4, 'Log Entregas SP',         NULL,            'AGUARDANDO_ENVIO', NULL, '2026-06-27', NULL),
(6, 'Correios Express',        'BR556677889SP', 'ENTREGUE',      '2026-07-06 10:00:00', '2026-07-12', '2026-07-11 12:00:00'),
(7, 'Log Entregas PR',         NULL,            'DEVOLVIDA',     '2026-07-11 09:00:00', '2026-07-17', NULL),
(8, 'Transportadora Rápida',   'BR665544332PR', 'SAIU_PARA_ENTREGA', '2026-07-16 08:00:00', '2026-07-20', NULL);
