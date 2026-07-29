# Modelagem de Banco de Dados — E-commerce

Projeto desenvolvido para o desafio de modelagem lógica de banco de dados
aplicada a um cenário de **e-commerce**. O projeto contempla a criação do
esquema (DDL), a persistência de dados de teste (DML) e um conjunto de
consultas SQL — do nível simples ao mais avançado — para explorar o modelo.

## 📁 Estrutura do repositório

```
ecommerce-db-project/
├── README.md
└── script/
    ├── 01_schema.sql   -- criação das tabelas, PKs, FKs, constraints e triggers
    ├── 02_seed.sql     -- inserção de dados de teste
    └── 03_queries.sql  -- consultas SQL (SELECT, WHERE, ORDER BY, HAVING, JOIN...)
```

## 🗺️ Descrição do projeto lógico

O modelo parte de um cenário clássico de e-commerce (clientes, produtos,
pedidos, pagamentos, vendedores/fornecedores e entregas) e incorpora três
refinamentos solicitados no desafio, todos tratados como relacionamentos do
**Modelo EER (Enhanced Entity-Relationship)**:

### 1. Cliente PF ou PJ (Especialização exclusiva e total)
A entidade `cliente` é uma **superclasse** com um atributo discriminador
(`tipo_pessoa`), e as subclasses `pessoa_fisica` e `pessoa_juridica` guardam
os atributos específicos de cada tipo (CPF/data de nascimento e CNPJ/razão
social, respectivamente). O relacionamento é **1:1 identificador** entre
`cliente` e sua subclasse correspondente.

Para garantir a regra de negócio *"uma conta pode ser PJ ou PF, mas nunca as
duas"*, além da FK, foram criadas **triggers** (`trg_pf_before_insert` e
`trg_pj_before_insert`) que impedem:
- o cadastro em `pessoa_fisica` de um cliente marcado como `PJ` (e vice-versa);
- o cadastro do mesmo `id_cliente` simultaneamente em `pessoa_fisica` **e**
  `pessoa_juridica`.

### 2. Múltiplas formas de pagamento (Relacionamento N:N)
Um cliente pode cadastrar **mais de uma forma de pagamento** (cartão de
crédito, débito, boleto, Pix). Isso é modelado como um relacionamento **N:N**
entre `cliente` e `forma_pagamento`, resolvido pela tabela associativa
`cliente_pagamento`, que também guarda atributos próprios da associação
(detalhe do meio de pagamento e se é o método principal do cliente). Cada
`pedido` referencia qual forma de pagamento cadastrada foi usada naquela
compra.

### 3. Entrega com status e código de rastreio
A entidade `entrega` foi modelada em relação **1:1** com `pedido` (cada
pedido gera exatamente uma entrega) e concentra os atributos de
acompanhamento logístico: `status_entrega` (enum com o ciclo de vida da
entrega) e `codigo_rastreio`, além de transportadora e datas de envio/entrega.

### Demais entidades do modelo
- **`vendedor`** e **`fornecedor`**: entidades distintas, cada uma com seu
  próprio documento (CPF/CNPJ). Um mesmo agente de negócio pode aparecer nas
  duas tabelas (com o mesmo documento), permitindo responder se um vendedor
  também atua como fornecedor.
- **`produto`**: pertence a um `vendedor` (quem vende no marketplace) e se
  relaciona **N:N** com `fornecedor` através de `produto_fornecedor` (um
  produto pode ter mais de um fornecedor, com preços de fornecimento
  distintos).
- **`estoque`**: relação **1:1** com `produto`, guardando quantidade
  disponível e depósito.
- **`pedido`** e **`item_pedido`**: `pedido` se relaciona **N:N** com
  `produto` através da tabela associativa `item_pedido`, que guarda
  quantidade, preço unitário praticado e desconto — preservando o histórico
  de preço mesmo que o produto mude de valor depois.
- **`endereco`**: relação **1:N** com `cliente` (um cliente pode ter vários
  endereços de entrega/cobrança).

### Diagrama conceitual (resumo textual das cardinalidades)

```
cliente 1───1 pessoa_fisica         cliente 1───1 pessoa_juridica
cliente 1───N endereco
cliente N───N forma_pagamento   (via cliente_pagamento)
cliente 1───N pedido
vendedor 1───N pedido
vendedor 1───N produto
produto  N───N fornecedor       (via produto_fornecedor)
produto  1───1 estoque
pedido   N───N produto          (via item_pedido)
pedido   1───1 entrega
```

## 🛠️ Como executar

1. Crie um banco MySQL (5.7+/8.0) e execute os scripts na ordem:
   ```sql
   SOURCE script/01_schema.sql;
   SOURCE script/02_seed.sql;
   SOURCE script/03_queries.sql;
   ```
2. Ou importe os arquivos diretamente pelo MySQL Workbench / DBeaver / linha
   de comando (`mysql -u usuario -p < script/01_schema.sql`, e assim por
   diante).

## 🔎 Consultas SQL (`03_queries.sql`)

O arquivo de queries está organizado nas seções abaixo, cada uma respondendo
a perguntas de negócio concretas:

| Seção | Cláusulas demonstradas | Exemplos de perguntas respondidas |
|---|---|---|
| 1. Recuperações simples | `SELECT`, `DISTINCT` | Quais produtos existem? Quais transportadoras já atuaram? |
| 2. Filtros | `WHERE`, `BETWEEN`, `IS NULL` | Quais produtos custam mais de R$1.000? Quais pedidos estão entregues? |
| 3. Atributos derivados | expressões, `TIMESTAMPDIFF`, `DATEDIFF` | Qual o valor líquido de cada item? Qual a idade dos clientes PF? Qual a margem estimada por produto? |
| 4. Ordenações | `ORDER BY` | Produtos do mais caro ao mais barato; pedidos mais recentes primeiro |
| 5. Filtros de grupo | `GROUP BY` + `HAVING` | Quantos pedidos cada cliente fez (mais de 1)? Quais produtos venderam mais de 5 unidades? Quais fornecedores têm preço médio acima de R$500? |
| 6. Junções | `INNER JOIN`, `LEFT JOIN` | Algum vendedor também é fornecedor? Relação de produtos, fornecedores e estoque; relação de fornecedores e produtos que fornecem; pedido completo ponta a ponta |

## 👤 Autor

Projeto desenvolvido como resolução de desafio de modelagem lógica de banco
de dados para cenário de e-commerce.
