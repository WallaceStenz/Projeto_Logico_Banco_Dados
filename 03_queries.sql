-- =========================================================================
-- PROJETO: Modelagem de Banco de Dados para E-commerce
-- ARQUIVO : 03_queries.sql
-- DESCRIÇÃO: Consultas SQL contemplando SELECT, WHERE, atributos derivados,
--            ORDER BY, GROUP BY/HAVING e JOINs entre tabelas.
-- =========================================================================

USE ecommerce_db;

-- =========================================================================
-- 1) RECUPERAÇÕES SIMPLES (SELECT)
-- =========================================================================

-- 1.1 Quais são todos os produtos cadastrados e seus preços?
SELECT nome, categoria, preco
FROM produto;

-- 1.2 Quais clientes estão cadastrados na base (nome, tipo e e-mail)?
SELECT nome, tipo_pessoa, email
FROM cliente;

-- 1.3 Quais são todas as transportadoras que já realizaram alguma entrega?
SELECT DISTINCT transportadora
FROM entrega;


-- =========================================================================
-- 2) FILTROS (WHERE)
-- =========================================================================

-- 2.1 Quais produtos custam mais de R$ 1.000,00?
SELECT nome, preco
FROM produto
WHERE preco > 1000.00;

-- 2.2 Quais pedidos estão com status "ENTREGUE"?
SELECT id_pedido, id_cliente, data_pedido, status_pedido
FROM pedido
WHERE status_pedido = 'ENTREGUE';

-- 2.3 Quais clientes são Pessoa Jurídica (PJ)?
SELECT nome, email
FROM cliente
WHERE tipo_pessoa = 'PJ';

-- 2.4 Quais entregas ainda não possuem código de rastreio gerado?
SELECT id_pedido, transportadora, status_entrega
FROM entrega
WHERE codigo_rastreio IS NULL;

-- 2.5 Quais produtos da categoria 'Eletrônicos' custam entre R$300 e R$3000?
SELECT nome, categoria, preco
FROM produto
WHERE categoria = 'Eletrônicos'
  AND preco BETWEEN 300.00 AND 3000.00;


-- =========================================================================
-- 3) EXPRESSÕES / ATRIBUTOS DERIVADOS
-- =========================================================================

-- 3.1 Valor líquido de cada item de pedido (quantidade x preço - desconto)
--     e o percentual de desconto aplicado.
SELECT
    id_pedido,
    id_produto,
    quantidade,
    preco_unitario,
    desconto,
    (quantidade * preco_unitario) AS valor_bruto,
    (quantidade * preco_unitario) - desconto AS valor_liquido,
    ROUND((desconto / (quantidade * preco_unitario)) * 100, 2) AS percentual_desconto
FROM item_pedido;

-- 3.2 Idade atual de cada cliente Pessoa Física.
SELECT
    c.nome,
    pf.data_nascimento,
    TIMESTAMPDIFF(YEAR, pf.data_nascimento, CURDATE()) AS idade
FROM cliente c
INNER JOIN pessoa_fisica pf ON pf.id_cliente = c.id_cliente;

-- 3.3 Margem de lucro estimada por produto (preço de venda - menor preço de
--     fornecimento cadastrado).
SELECT
    p.nome,
    p.preco AS preco_venda,
    MIN(pf.preco_fornecimento) AS menor_preco_fornecimento,
    p.preco - MIN(pf.preco_fornecimento) AS margem_estimada
FROM produto p
INNER JOIN produto_fornecedor pf ON pf.id_produto = p.id_produto
GROUP BY p.id_produto, p.nome, p.preco;

-- 3.4 Quantos dias, em média, uma entrega já concluída levou entre o envio
--     e a entrega efetiva? (atributo derivado por linha + agregação)
SELECT
    id_pedido,
    data_envio,
    data_entrega_realizada,
    DATEDIFF(data_entrega_realizada, data_envio) AS dias_em_transito
FROM entrega
WHERE data_entrega_realizada IS NOT NULL;


-- =========================================================================
-- 4) ORDENAÇÕES (ORDER BY)
-- =========================================================================

-- 4.1 Produtos do mais caro para o mais barato.
SELECT nome, categoria, preco
FROM produto
ORDER BY preco DESC;

-- 4.2 Pedidos ordenados da data mais recente para a mais antiga.
SELECT id_pedido, id_cliente, data_pedido, status_pedido
FROM pedido
ORDER BY data_pedido DESC;

-- 4.3 Clientes ordenados por nome (ordem alfabética), depois por tipo.
SELECT nome, tipo_pessoa
FROM cliente
ORDER BY nome ASC, tipo_pessoa ASC;


-- =========================================================================
-- 5) CONDIÇÕES DE FILTRO AOS GRUPOS (HAVING)
-- =========================================================================

-- 5.1 Quantos pedidos foram feitos por cada cliente? Mostrar apenas quem
--     fez mais de 1 pedido.
SELECT
    c.id_cliente,
    c.nome,
    COUNT(pe.id_pedido) AS total_pedidos
FROM cliente c
INNER JOIN pedido pe ON pe.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome
HAVING COUNT(pe.id_pedido) > 1
ORDER BY total_pedidos DESC;

-- 5.2 Quais produtos já venderam, ao todo, mais de 5 unidades (somando
--     todos os pedidos)?
SELECT
    p.id_produto,
    p.nome,
    SUM(ip.quantidade) AS total_vendido
FROM produto p
INNER JOIN item_pedido ip ON ip.id_produto = p.id_produto
GROUP BY p.id_produto, p.nome
HAVING SUM(ip.quantidade) > 5
ORDER BY total_vendido DESC;

-- 5.3 Quais fornecedores têm preço médio de fornecimento acima de R$ 500,00?
SELECT
    f.id_fornecedor,
    f.nome,
    ROUND(AVG(pf.preco_fornecimento), 2) AS preco_medio_fornecimento
FROM fornecedor f
INNER JOIN produto_fornecedor pf ON pf.id_fornecedor = f.id_fornecedor
GROUP BY f.id_fornecedor, f.nome
HAVING AVG(pf.preco_fornecimento) > 500.00;

-- 5.4 Quais vendedores geraram um valor total em pedidos maior que R$ 3.000,00?
SELECT
    v.id_vendedor,
    v.nome,
    SUM(ip.quantidade * ip.preco_unitario - ip.desconto) AS valor_total_vendido
FROM vendedor v
INNER JOIN pedido pe ON pe.id_vendedor = v.id_vendedor
INNER JOIN item_pedido ip ON ip.id_pedido = pe.id_pedido
GROUP BY v.id_vendedor, v.nome
HAVING SUM(ip.quantidade * ip.preco_unitario - ip.desconto) > 3000.00
ORDER BY valor_total_vendido DESC;


-- =========================================================================
-- 6) JUNÇÕES ENTRE TABELAS (JOINs) — visão mais complexa dos dados
-- =========================================================================

-- 6.1 Algum vendedor também é fornecedor? (comparação pelo documento/CNPJ)
SELECT
    v.id_vendedor,
    v.nome AS nome_vendedor,
    f.id_fornecedor,
    f.nome AS nome_fornecedor,
    v.documento
FROM vendedor v
INNER JOIN fornecedor f ON f.documento = v.documento;

-- 6.2 Relação de produtos, fornecedores e estoque disponível.
SELECT
    p.nome AS produto,
    f.nome AS fornecedor,
    pf.preco_fornecimento,
    e.quantidade AS estoque_disponivel,
    e.deposito
FROM produto p
INNER JOIN produto_fornecedor pf ON pf.id_produto = p.id_produto
INNER JOIN fornecedor f ON f.id_fornecedor = pf.id_fornecedor
INNER JOIN estoque e ON e.id_produto = p.id_produto
ORDER BY p.nome;

-- 6.3 Relação de nomes de fornecedores e nomes dos produtos que fornecem.
SELECT
    f.nome AS fornecedor,
    GROUP_CONCAT(p.nome ORDER BY p.nome SEPARATOR ', ') AS produtos_fornecidos
FROM fornecedor f
INNER JOIN produto_fornecedor pf ON pf.id_fornecedor = f.id_fornecedor
INNER JOIN produto p ON p.id_produto = pf.id_produto
GROUP BY f.id_fornecedor, f.nome
ORDER BY f.nome;

-- 6.4 Pedidos completos: cliente, vendedor, itens, valores e status de entrega
--     (junção de 6 tabelas — visão consolidada do pedido "ponta a ponta").
SELECT
    pe.id_pedido,
    c.nome           AS cliente,
    c.tipo_pessoa,
    v.nome           AS vendedor,
    p.nome           AS produto,
    ip.quantidade,
    ip.preco_unitario,
    (ip.quantidade * ip.preco_unitario - ip.desconto) AS valor_item,
    pe.status_pedido,
    en.status_entrega,
    en.codigo_rastreio
FROM pedido pe
INNER JOIN cliente c        ON c.id_cliente = pe.id_cliente
INNER JOIN vendedor v       ON v.id_vendedor = pe.id_vendedor
INNER JOIN item_pedido ip   ON ip.id_pedido = pe.id_pedido
INNER JOIN produto p        ON p.id_produto = ip.id_produto
LEFT JOIN entrega en        ON en.id_pedido = pe.id_pedido
ORDER BY pe.id_pedido;

-- 6.5 Quais são as formas de pagamento cadastradas por cada cliente?
--     (evidencia o refinamento: cliente pode ter mais de uma forma de pagamento)
SELECT
    c.nome AS cliente,
    fp.descricao AS forma_pagamento,
    cp.detalhe,
    cp.principal
FROM cliente c
INNER JOIN cliente_pagamento cp ON cp.id_cliente = c.id_cliente
INNER JOIN forma_pagamento fp   ON fp.id_forma_pagamento = cp.id_forma_pagamento
ORDER BY c.nome, cp.principal DESC;

-- 6.6 Clientes PF e PJ em uma única visão, usando LEFT JOIN + COALESCE
--     para mostrar o documento (CPF ou CNPJ) de identificação de cada um.
SELECT
    c.id_cliente,
    c.nome,
    c.tipo_pessoa,
    COALESCE(pf.cpf, pj.cnpj) AS documento
FROM cliente c
LEFT JOIN pessoa_fisica pf    ON pf.id_cliente = c.id_cliente
LEFT JOIN pessoa_juridica pj  ON pj.id_cliente = c.id_cliente
ORDER BY c.nome;
