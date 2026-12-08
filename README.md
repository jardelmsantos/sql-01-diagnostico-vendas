# Diagnóstico de vendas de um e-commerce brasileiro com SQL

Análise exploratória das vendas da Olist, marketplace brasileiro, feita em PostgreSQL. O objetivo foi responder às perguntas que uma diretoria comercial faria sobre o desempenho do negócio: quanto se vende, onde, de que forma o cliente paga, quanto o frete pesa e quanto se perde com cancelamentos.

## Contexto

A Olist conecta pequenos lojistas aos grandes marketplaces do país. A base pública disponibilizada pela empresa reúne cerca de 100 mil pedidos feitos entre setembro de 2016 e outubro de 2018, com informações de clientes, produtos, vendedores, pagamentos, frete e avaliações.

Parti de uma pergunta ampla ("como estão as vendas?") e a dividi em oito perguntas objetivas, cada uma respondida por uma consulta no arquivo [`sql/03_analises.sql`](sql/03_analises.sql).

## Dados

- Fonte: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)
- 9 tabelas em CSV, carregadas no PostgreSQL com o comando `COPY`
- Volume: 99.441 pedidos, 112.650 itens e cerca de 1 milhão de registros de geolocalização

## Ferramentas

PostgreSQL 19, VS Code (extensão PostgreSQL da Microsoft) e Git.

## Definições adotadas

Para que os números fossem comparáveis entre as análises, defini as métricas antes de escrever as consultas:

| Métrica | Definição |
| --- | --- |
| Venda | Pedido com status `delivered` (entregue) |
| Faturamento | Soma do preço dos produtos (`price`), sem frete |
| Valor pago | Soma do que o cliente pagou (`payment_value`), incluindo frete |
| Ticket médio | Faturamento dividido pelo número de pedidos distintos |
| Período de tendência | Janeiro de 2017 a agosto de 2018, os meses com dados completos |

## Principais resultados

**1. A operação entrega 97% dos pedidos.** Dos 99.441 pedidos, 96.478 foram entregues. Eles somam R$ 13,22 milhões em produtos, com ticket médio de R$ 137,04.

**2. O negócio cresceu forte em 2017 e estabilizou em 2018.** O faturamento mensal passou de R$ 112 mil em janeiro de 2017 para R$ 988 mil em novembro, mês da Black Friday (alta de 52% sobre outubro). Em 2018, ficou entre R$ 826 mil e R$ 978 mil por mês, sem nova expansão. Mesmo assim, de janeiro a agosto o faturamento de 2018 foi 141% maior que o do mesmo período de 2017. Entender o motivo dessa estabilização é o próximo passo natural da análise.

**3. Volume e valor são coisas diferentes.** As dez maiores categorias concentram 62% do faturamento, e cada uma chega lá por um caminho:

| Categoria | Pedidos | Faturamento | Ticket médio |
| --- | --- | --- | --- |
| Beleza e saúde | 8.647 | R$ 1,23 mi | R$ 142,61 |
| Relógios e presentes | 5.495 | R$ 1,17 mi | R$ 212,22 |
| Cama, mesa e banho | 9.272 | R$ 1,02 mi | R$ 110,38 |

Cama, mesa e banho tem o maior número de pedidos, mas relógios e presentes fatura mais com 40% menos vendas, porque seu ticket é quase o dobro.

**4. As vendas se concentram no Sudeste, e o ticket sobe com a distância.** São Paulo responde por 42% dos pedidos e 38% do faturamento. Somado, o Sudeste chega a 69% dos pedidos. O ticket médio, porém, faz o caminho inverso: é o menor do país em São Paulo (R$ 125,12) e chega a R$ 217,77 na Paraíba.

**5. O frete ajuda a explicar esse padrão.** Em média, o frete equivale a 16,6% do valor dos produtos (R$ 22,79 por pedido). Em São Paulo, a proporção é de 13,9%; em Roraima, de 28,1%, com frete médio de R$ 48,34. Para um produto de R$ 50, isso significa pagar quase o mesmo valor só de entrega. A hipótese é que o cliente de regiões mais distantes evita comprar online itens de baixo valor, o que eleva o ticket médio desses estados e reduz o volume de pedidos.

**6. O cartão de crédito domina, e o parcelamento viabiliza as compras maiores.** O crédito aparece em 77% dos pedidos, com média de 3,5 parcelas. O ticket cresce junto com o parcelamento: R$ 95,79 à vista, R$ 208,76 em 6x e R$ 411,58 em 10x. Os clientes também se concentram em números "redondos": foram 5.137 pedidos em 10x contra apenas 618 em 9x, reflexo das ofertas de "10x sem juros" comuns no varejo. O boleto vem em segundo lugar, com 20% dos pedidos.

**7. As perdas são baixas, mas atingem os pedidos mais caros.** Pedidos cancelados ou indisponíveis somam 1.234 casos e R$ 270 mil, o equivalente a 1,7% do valor entregue. O ticket desses pedidos, no entanto, é de R$ 218,59, 37% acima do ticket dos entregues (R$ 159,85, considerando o valor pago com frete).

## Recomendações

- Investigar a queda do ritmo de crescimento em 2018, começando pela taxa de recompra dos clientes.
- Testar subsídio de frete ou parcerias logísticas no Norte e Nordeste, medindo o efeito sobre o número de pedidos de menor valor.
- Mapear as categorias com mais cancelamentos e indisponibilidade, já que as perdas se concentram em pedidos de maior valor.
- Manter a política de parcelamento em 10x como alavanca de ticket em categorias de maior valor.

## Limitações e qualidade dos dados

- Os meses de 2016 e de setembro e outubro de 2018 têm poucos registros e foram excluídos da análise de tendência.
- Um pedido entregue não tem registro de pagamento. Por isso a pergunta 8 usa `LEFT JOIN`, para não perdê-lo da contagem.
- Há 2 pagamentos com cartão de crédito registrados com 0 parcelas, o que indica erro de cadastro.
- Um mesmo pedido pode ter mais de um pagamento (por exemplo, voucher e cartão). Por isso a soma de pedidos por forma de pagamento passa do total de pedidos.
- O campo `review_id` tem valores repetidos, e por isso a tabela de avaliações não tem chave primária.
- Os dados vão de 2016 a 2018, antes do Pix. O peso do boleto e do débito seria diferente hoje.

## Como reproduzir

1. Instale o PostgreSQL e crie um banco chamado `portfolio`.
2. Baixe o dataset no Kaggle e coloque os 9 arquivos CSV em `C:/dados/olist/` (ou ajuste os caminhos no script).
3. Execute, nesta ordem:
   - [`sql/01_criar_tabelas.sql`](sql/01_criar_tabelas.sql): cria o schema `olist`, as tabelas e faz a carga
   - [`sql/02_validacao.sql`](sql/02_validacao.sql): confere a quantidade de linhas de cada tabela
   - [`sql/03_analises.sql`](sql/03_analises.sql): responde às perguntas de negócio

## Estrutura do repositório

```
sql-01-diagnostico-vendas/
├── sql/
│   ├── 01_criar_tabelas.sql
│   ├── 02_validacao.sql
│   └── 03_analises.sql
├── .gitignore
└── README.md
```

Os arquivos CSV não estão no repositório por causa do tamanho. Eles podem ser baixados no link da seção Dados.

## Autor

Jardel Santos. Formado em Administração, com experiência em serviços financeiros e meios de pagamento, em transição para a área de dados.

[LinkedIn](https://www.linkedin.com/in/jardel-santos-570bb222a/)
