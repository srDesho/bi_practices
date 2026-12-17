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















