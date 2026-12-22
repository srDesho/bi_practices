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



















































