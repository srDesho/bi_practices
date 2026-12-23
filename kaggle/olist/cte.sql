-- Ejercicio 1. Ticket promedio por pedido
-- Arma un CTE con una fila por pedido entregado y su total (suma de price).
-- Luego, desde ese CTE, devuelve: número de pedidos, ventas totales y ticket promedio.

with ticket_por_pedido as (
	select i.order_id pedido,
	SUM(i.price) total
	from olist_order_items_dataset i
	join olist_orders_dataset o
		on i.order_id = o.order_id
	where o.order_status = 'delivered'
	group by pedido
)
select count(tpp.pedido) nro_pedidos, SUM(tpp.total) ventas_totales, ROUND(SUM(tpp.total) / count(tpp.pedido), 2) as ticket_promedio
from ticket_por_pedido tpp;

select * from olist_orders_dataset

-- Ejercicio 2. Meses por encima del promedio
-- Con dos CTE encadenados: el primero con las ventas por mes (solo entregados) 
-- y el segundo con el promedio mensual. Muestra solo los meses cuyas ventas superan ese promedio.

with ventas_por_mes as(
	select date_trunc('month', o.order_purchase_timestamp::timestamp) mes, sum(i.price) ventas
	from olist_orders_dataset o
	join olist_order_items_dataset i
		on o.order_id = i.order_id
	where o.order_status = 'delivered'
	group by mes
	order by mes
),
promedio_mensual as (
	select avg(ventas) promedio
	from ventas_por_mes
)
select vpm.mes, vpm.ventas venta
from ventas_por_mes vpm
cross join
promedio_mensual prom
where vpm.ventas > prom.promedio;

-- Ejercicio 3. Ventas por estado del vendedor
-- Arma un CTE con las ventas por vendedor (solo entregados).
-- Luego únelo con la tabla de vendedores y muestra los 5 estados con más ventas y cuántos vendedores tiene cada uno.

with ventas_por_vendedor as (
	select i.seller_id vendedor, SUM(i.price) ventas
	from olist_order_items_dataset i
	join olist_orders_dataset o
		on i.order_id = o.order_id
	where o.order_status = 'delivered'
	group by vendedor
)
select s.seller_state, SUM(vpv.ventas) ventas, count(vpv.vendedor) cantidad_vendedores
from ventas_por_vendedor vpv
join olist_sellers_dataset s
	on vpv.vendedor = s.seller_id
group by s.seller_state
order by ventas desc
limit 5;

select distinct seller_state from olist_sellers_dataset

-- Ejercicio 4. Categoría final de cada producto
-- Arma un CTE con una fila por producto y su categoría final: la traducción al inglés; si no tiene traducción, 
-- el nombre original; si no tiene categoría, 'sin categoría'. Luego cuenta productos por categoría.
-- Control: 74 filas en total, 'sin categoría' = 610, y la suma de todos los productos = 32.951.

with categoria_final_producto as (
	select p.product_category_name,
	case
		when p.product_category_name is null then 'sin categoría'
		when pc.product_category_name is null then p.product_category_name
		else pc.product_category_name_english
	end as categoria_final
	from olist_products_dataset p
	left join product_category_name_translation pc
		on p.product_category_name = pc.product_category_name
)
select c.categoria_final, count(c.categoria_final) total
from categoria_final_producto c
group by c.categoria_final
order by total desc;










































