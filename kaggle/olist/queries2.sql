-- Contar filas de cada tabla
select 'customers' tabla, count(*) filas
from public.olist_customers_dataset ocd	
union all
select 'geolocation', count(*)
from olist_geolocation_dataset ogd
union all
select 'order_items', count(*)
from olist_order_items_dataset ooid
union all
select 'order_payments', count(*)
from olist_order_payments_dataset oopd 
union all
select 'order_reviews', count(*)
from olist_order_reviews_dataset oord
union all
select 'orders', count(*)
from olist_orders_dataset ood
union all 
select 'products', count(*)
from olist_products_dataset opd
union all
select 'sellers', count(*)
from olist_sellers_dataset osd
union all
select 'category', count(*)
from product_category_name_translation pcnt;

-- 3. Estados y fechas
-- Consulta y resultado: estados de pedido con cuántos pedidos hay de cada uno, y la primera y última fecha de compra.
-- Yo añadí el uso de coalesce para recordar, y también agregué el rollup para aprender cómo funciona, 
-- lo que quería era ver el total en la misma tabla

select coalesce(o.order_status, 'total'), count(*) cantidad,
	min(o.order_purchase_timestamp) primera_compra, max(o.order_purchase_timestamp) ultima_compra
from olist_orders_dataset o
group by rollup (o.order_status);


select * from olist_order_items_dataset; -- sin flete, BRL
select * from olist_orders_dataset; -- entregados, fecha compra, 
select * from olist_sellers_dataset; -- estado brasil
select * from olist_customers_dataset ocd;
select * from olist_products_dataset; -- categoría de producto



-- Fase 2

-- 1. Filas por pedido
-- Comprobar cuántas filas de order_items tiene cada pedido.
-- Pega la consulta y las primeras filas del resultado. ¿Un pedido siempre es una sola fila en order_items?
select o.order_id, count(i.order_item_id) productos
from olist_orders_dataset o
join olist_order_items_dataset i
	on o.order_id = i.order_id
group by o.order_id
order by productos DESC
limit 10;


-- 2. Encontrar las categorías de products que no tienen traducción.
-- Objetivo 2: un LEFT JOIN de products hacia la traducción conserva todos los productos; luego filtra donde la traducción sea NULL y usa DISTINCT sobre la categoría.
select distinct p.product_category_name, t.product_category_name
from olist_products_dataset p
left join product_category_name_translation t
	on t.product_category_name = p.product_category_name
where t.product_category_name is null;

select count(*)
from olist_products_dataset
where product_category_name is null;

select count(*) from product_category_name_translation;
select count(distinct product_category_name) from olist_products_dataset;


-- 3. Pedidos por mes
-- Pega la consulta y describe qué meses tienen pocos pedidos. ¿Los usarías en el análisis? ¿Por qué?
-- Contar pedidos entregados por mes y detectar meses incompletos.
select date_trunc('month', o.order_purchase_timestamp::timestamp) mes, COUNT(o.order_id) cant_pedidos
from olist_orders_dataset o
where o.order_status = 'delivered'
group by mes
order by mes;

select * from olist_orders_dataset
WHERE order_purchase_timestamp BETWEEN '2016-09-01' AND '2016-09-31' and order_status = 'delivered';

-- 4. COUNT contra COUNT DISTINCT
-- Pega la consulta, los tres valores (suma del importe sin flete, COUNT(*) y COUNT(DISTINCT order_id)) y explica por qué los dos conteos son distintos.
select SUM(i.price) importe_sin_flete, count(*) filas, count(distinct o.order_id) pedidos
from olist_orders_dataset o
join olist_order_items_dataset i
	on o.order_id = i.order_id
where o.order_status = 'delivered';

select * from olist_orders_dataset;
select * from olist_order_items_dataset;


-- Pedidos por mes
select date_trunc('month', o.order_purchase_timestamp::timestamp) mes, count(o.order_id) cant_pedidos
from olist_orders_dataset o
where o.order_status = 'delivered'
group by mes
order by mes;








