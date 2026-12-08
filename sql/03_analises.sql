/* ==========================================================
   Projeto SQL 1 — Diagnóstico de Vendas (Olist)
   Autor: Jardel Santos
   Banco: PostgreSQL 19 | Schema: olist

   Definições usadas em todo o projeto:
   - Venda       = pedido com order_status = 'delivered'
   - Faturamento = SUM(price), só produtos, sem frete
   - Valor pago  = SUM(payment_value), produtos + frete
   - Tendência mensal: jan/2017 a ago/2018 (meses completos)
   ========================================================== */


-- ----------------------------------------------------------
-- Pergunta 1a: Quantos pedidos existem em cada status?
-- ----------------------------------------------------------
SELECT
    order_status,
    COUNT(*) AS total_pedidos
FROM olist.orders
GROUP BY order_status
ORDER BY total_pedidos DESC;


-- ----------------------------------------------------------
-- Pergunta 1b: Quantos pedidos foram entregues?
-- ----------------------------------------------------------
SELECT
    COUNT(*) AS pedidos_entregues
FROM olist.orders
WHERE order_status = 'delivered';


-- ----------------------------------------------------------
-- Pergunta 1c: Qual foi o faturamento total dos pedidos entregues?
-- ----------------------------------------------------------
SELECT
    SUM(oi.price) AS faturamento_produtos
FROM olist.orders AS o
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


-- ----------------------------------------------------------
-- Pergunta 2: Qual o faturamento e a quantidade de pedidos por mês?
-- ----------------------------------------------------------
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS mes,
    COUNT(DISTINCT o.order_id) AS qtd_pedidos,
    SUM(oi.price) AS faturamento
FROM olist.orders AS o
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY mes
ORDER BY mes;


-- ----------------------------------------------------------
-- Pergunta 3: Qual foi o ticket médio dos pedidos entregues?
-- Atenção: após o JOIN, cada linha é um item, não um pedido.
-- Por isso usamos COUNT(DISTINCT order_id), e não COUNT(*).
-- ----------------------------------------------------------
SELECT
    SUM(oi.price) AS faturamento,
    COUNT(DISTINCT o.order_id) AS qtd_pedidos,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist.orders AS o
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


-- ----------------------------------------------------------
-- Pergunta 4: Quais são as 10 categorias que mais faturam?
-- ----------------------------------------------------------
SELECT
    p.product_category_name AS categoria,
    SUM(oi.price) AS faturamento,
    COUNT(DISTINCT o.order_id) AS qtd_pedidos,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist.orders AS o
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
JOIN olist.products AS p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY faturamento DESC
LIMIT 10;


-- ----------------------------------------------------------
-- Pergunta 5: Quais estados mais compram?
-- ----------------------------------------------------------
SELECT
    c.customer_state AS estado,
    COUNT(DISTINCT o.order_id) AS qtd_pedidos,
    SUM(oi.price) AS faturamento,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist.orders AS o
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
JOIN olist.customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY faturamento DESC;


-- ----------------------------------------------------------
-- Pergunta 6a: Quais formas de pagamento os clientes mais usam
--              e em quantas parcelas? (versão resumida)
-- Obs.: um pedido pode ter mais de um pagamento (ex.: voucher
-- + cartão), por isso a soma de qtd_pedidos passa de 96.478.
-- ----------------------------------------------------------
SELECT
    op.payment_type AS forma_pagamento,
    ROUND(AVG(op.payment_installments), 1) AS media_parcelas,
    COUNT(DISTINCT o.order_id) AS qtd_pedidos,
    SUM(op.payment_value) AS valor_pago,
    ROUND(SUM(op.payment_value) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist.orders AS o
JOIN olist.order_payments AS op
    ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
GROUP BY op.payment_type
ORDER BY valor_pago DESC;


-- ----------------------------------------------------------
-- Pergunta 6b: Formas de pagamento por número de parcelas
--              (análise de aprofundamento)
-- ----------------------------------------------------------
SELECT
    op.payment_type AS forma_pagamento,
    op.payment_installments AS parcelas,
    COUNT(DISTINCT o.order_id) AS qtd_pedidos,
    SUM(op.payment_value) AS valor_pago,
    ROUND(SUM(op.payment_value) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist.orders AS o
JOIN olist.order_payments AS op
    ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
GROUP BY op.payment_type, op.payment_installments
ORDER BY valor_pago DESC;


-- ----------------------------------------------------------
-- Pergunta 7a: Quanto o frete pesa no valor dos pedidos?
-- ----------------------------------------------------------
SELECT
    SUM(oi.freight_value) AS valor_frete,
    SUM(oi.price) AS valor_produtos,
    ROUND(SUM(oi.freight_value) / COUNT(DISTINCT o.order_id), 2) AS frete_medio_por_pedido,
    ROUND(100.0 * SUM(oi.freight_value) / SUM(oi.price), 1) AS pct_frete
FROM olist.orders AS o
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


-- ----------------------------------------------------------
-- Pergunta 7b: Quanto o frete pesa no valor dos pedidos, por estado?
-- ----------------------------------------------------------
SELECT
    c.customer_state AS estado,
    SUM(oi.freight_value) AS valor_frete,
    SUM(oi.price) AS valor_produtos,
    ROUND(SUM(oi.freight_value) / COUNT(DISTINCT o.order_id), 2) AS frete_medio_por_pedido,
    ROUND(100.0 * SUM(oi.freight_value) / SUM(oi.price), 1) AS pct_frete
FROM olist.orders AS o
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
JOIN olist.customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY pct_frete DESC;


-- ----------------------------------------------------------
-- Pergunta 8: Quantos pedidos foram perdidos (cancelados ou
--             indisponíveis) e quanto isso representa em dinheiro?
-- Obs.: LEFT JOIN porque 1 pedido entregue não tem registro de
-- pagamento; com JOIN comum ele sumiria do resultado.
-- ----------------------------------------------------------
SELECT
    CASE
        WHEN o.order_status = 'delivered' THEN 'Entregue'
        WHEN o.order_status IN ('canceled', 'unavailable') THEN 'Perdido'
        ELSE 'Em andamento'
    END AS situacao,
    COUNT(DISTINCT o.order_id) AS qtd_pedidos,
    SUM(op.payment_value) AS valor_pago,
    ROUND(SUM(op.payment_value) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist.orders AS o
LEFT JOIN olist.order_payments AS op
    ON o.order_id = op.order_id
GROUP BY situacao
ORDER BY qtd_pedidos DESC;