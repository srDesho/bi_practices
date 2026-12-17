select * from olist_order_reviews_dataset oord

-- truncate table olist_order_reviews_dataset;

SELECT
    'clientes' AS tabla,
    COUNT(*) AS filas,
    COUNT(customer_id) AS ids_no_nulos,
    COUNT(DISTINCT customer_id) AS ids_distintos
FROM public.olist_customers_dataset

UNION ALL

SELECT
    'pedidos',
    COUNT(*),
    COUNT(order_id),
    COUNT(DISTINCT order_id)
FROM public.olist_orders_dataset

UNION ALL

SELECT
    'productos',
    COUNT(*),
    COUNT(product_id),
    COUNT(DISTINCT product_id)
FROM public.olist_products_dataset

UNION ALL

SELECT
    'vendedores',
    COUNT(*),
    COUNT(seller_id),
    COUNT(DISTINCT seller_id)
FROM public.olist_sellers_dataset;

-- Crear clave primaria
alter table public.olist_customers_dataset
add constraint pk_customers
primary key (customer_id);

alter table public.olist_orders_dataset
add constraint pk_orders
primary key (order_id);

alter table public.olist_products_dataset 
add constraint pk_products
primary key (product_id);

alter table public.olist_sellers_dataset
add constraint pk_sellers
primary key (seller_id)

alter table public.olist_order_reviews_dataset 
add constraint pk_reviews
primary key (order_id);

SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS cantidad
FROM public.olist_geolocation_dataset
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(*) > 1
ORDER BY cantidad DESC;

-- Ver todas las primary key
SELECT
    tc.table_name AS tabla,
    tc.constraint_name AS nombre_pk,
    kcu.column_name AS columna,
    kcu.ordinal_position AS posicion
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_catalog = kcu.constraint_catalog
   AND tc.constraint_schema = kcu.constraint_schema
   AND tc.constraint_name = kcu.constraint_name
   AND tc.table_name = kcu.table_name
WHERE tc.constraint_type = 'PRIMARY KEY'
  AND tc.table_schema = 'public'
ORDER BY tabla, posicion;


ALTER TABLE public.olist_order_items_dataset
ADD CONSTRAINT fk_items_order
FOREIGN KEY (order_id)
REFERENCES public.olist_orders_dataset (order_id);

alter table public.olist_order_items_dataset
add constraint fk_items_product
foreign key (product_id)
references public.olist_products_dataset;

alter table public.olist_order_items_dataset
add constraint fk_items_seller
foreign key (seller_id)
references public.olist_sellers_dataset;

alter table public.olist_order_reviews_dataset
add constraint fk_reviews_order
foreign key (order_id)
references public.olist_orders_dataset

alter table public.olist_order_payments_dataset
add constraint fk_payments_order
foreign key (order_id)
references public.olist_orders_dataset

alter table public.olist_orders_dataset 
add constraint fk_orders_customer
foreign key (customer_id)
references public.olist_customers_dataset

alter table public.olist_products_dataset 
add constraint fk_products_category_translation
foreign key (product_category_name)
references public.product_category_name_translation

SELECT DISTINCT
    p.product_category_name
FROM public.olist_products_dataset AS p
LEFT JOIN public.product_category_name_translation AS t
    ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;

-- Ver pk y fk
SELECT
    t.relname AS tabla,
    c.conname AS restriccion,
    CASE c.contype
        WHEN 'p' THEN 'PRIMARY KEY'
        WHEN 'f' THEN 'FOREIGN KEY'
    END AS tipo,
    pg_get_constraintdef(c.oid) AS definicion
FROM pg_constraint AS c
JOIN pg_class AS t
    ON t.oid = c.conrelid
JOIN pg_namespace AS n
    ON n.oid = t.relnamespace
WHERE n.nspname = 'public'
  AND c.contype IN ('p', 'f')
ORDER BY tabla, tipo, restriccion;

-- Cada valor de order_status.
-- Cuántos pedidos tiene.
-- Los resultados ordenados de mayor a menor cantidad.

select
	order_status,
	COUNT(*) as cantidad_pedidos
from public.olist_orders_dataset
group by order_status
order by cantidad_pedidos desc;
	
-- ¿Cuántas líneas contienen los pedidos entregados, cuántos pedidos distintos representan y cuánto suman sus productos?
select
	COUNT(*) as cantidad_lineas,
	COUNT(distinct o.order_id) as cantidad_pedidos,
	SUM(i.price) as importe_productos,
	SUM(i.price) / count(distinct o.order_id) as importe_promedio_por_pedido
from public.olist_orders_dataset as o
join public.olist_order_items_dataset i
on o.order_id = i.order_id
where o.order_status = 'delivered';

select count(distinct order_id) cantidad_pedidos from public.olist_orders_dataset;
	
	
-- Necesitamos añadir clientes al cruce, porque ahí está customer_state.

-- Construye una consulta que:
-- 1. Mantenga el cruce entre pedidos o y líneas i.
-- 2. Añada olist_customers_dataset AS c, uniendo o.customer_id con c.customer_id.
-- 3. Filtre solo pedidos delivered.
-- 4. Muestre por cada c.customer_state:
--    - Pedidos distintos.
--    - Suma de i.price.
-- 5. Agrupe por estado y ordene por importe de mayor a menor.	
	
select
	COUNT(*) as cantidad_lineas,
	COUNT(distinct o.order_id) as cantidad_pedidos,
	SUM(i.price) as importe_productos,
	SUM(i.price) / count(distinct o.order_id) as importe_promedio_por_pedido,
	c.customer_state estado
from public.olist_orders_dataset as o
join public.olist_order_items_dataset i
on o.order_id = i.order_id
join public.olist_customers_dataset c
on o.customer_id = c.customer_id
where o.order_status = 'delivered'
group by estado
order by importe_productos DESC;
	

-- ¿Cuántos pedidos entregados se compraron cada mes y cuánto sumaron sus productos?
select
	DATE_TRUNC('month', o.order_purchase_timestamp::timestamp) mes,
	COUNT(distinct o.order_id) cantidad_pedidos,
	SUM(i.price) importe_producto,
	SUM(i.price) / COUNT(distinct o.order_id) importe_promedio_por_pedido
from public.olist_orders_dataset as o
join public.olist_order_items_dataset i
on o.order_id = i.order_id
where o.order_status = 'delivered'
group by mes
order by mes;


-- Para comprobar resultados de la consultas podemos hacer lo siguiente:
-- 1. Sumar los resultados mensuales

-- Usaremos una CTE: una consulta temporal con nombre, disponible durante esa ejecución. Ejecuta:
with resumen_mensual as (
	select
		DATE_TRUNC(
			'month', o.order_purchase_timestamp::timestamp	
		) as mes,
		count(distinct o.order_id) cantidad_pedidos,
		SUM(i.price) importe_producto
	from public.olist_orders_dataset o
	join public.olist_order_items_dataset i
		on o.order_id = i.order_id
	WHERE o.order_status = 'delivered'
    GROUP BY mes
)
select
	SUM(cantidad_pedidos) as total_pedidos,
	SUM(importe_producto) as total_importe
from resumen_mensual;

-- 2. Comprobar que no perdemos pedidos entregados en el cruce
select COUNT(*) entregados_sin_lineas
from public.olist_orders_dataset o
where o.order_status = 'delivered'
	and not exists (
		select 1
		from public.olist_order_items_dataset i
		where i.order_id  = o.order_id
	);

-- 3. Buscar líneas repetidas
-- Una línea se identifica por la combinación de pedido y número de línea:
select 
	order_id,
	order_item_id,
	COUNT(*) repeticiones
from public.olist_order_items_dataset
group by order_id, order_item_id


-- 4. Comprobar precios faltantes

-- SUM ignora los valores nulos; por eso debemos buscarlos:

select count(*) lineas_sin_precio
from public.olist_orders_dataset AS o
join public.olist_order_items_dataset i
	on o.order_id = i.order_id
where o.order_status = 'delivered'
	and i.price is null;

-- Usamos desde el 1 de septiembre incluido hasta el 1 de octubre excluido para abarcar todo septiembre, incluidas las horas del último día.
select
	o.order_id,
	o.order_purchase_timestamp,
	i.order_item_id,
	i.price
from public.olist_orders_dataset as o
join public.olist_order_items_dataset as i
	on o.order_id = i.order_id
where o.order_status = 'delivered'
	and o.order_purchase_timestamp::timestamp >= TIMESTAMP '2016-09-01'
	and o.order_purchase_timestamp::timestamp < TIMESTAMP '2016-10-01'
order by o.order_id, i.order_item_id;


-- Obtener una fila por línea de pedido entregado. Así Power BI podrá recalcular los indicadores al filtrar por fecha o estado.
select
	o.order_id,
	i.order_item_id,
	o.order_purchase_timestamp,
	c.customer_state,
	i.price
from public.olist_orders_dataset as o
join public.olist_order_items_dataset i
	on o.order_id = i.order_id
join public.olist_customers_dataset c
	on o.customer_id = c.customer_id
where o.order_status = 'delivered';

-- verificar cuántas líneas debe devolver
SELECT COUNT(*) AS cantidad_lineas
FROM public.olist_orders_dataset AS o
JOIN public.olist_order_items_dataset AS i
    ON o.order_id = i.order_id
JOIN public.olist_customers_dataset AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered';














	
	
	
