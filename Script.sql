--инфо по схемам в бд, нам нужна afisha
SELECT s.schema_name 
FROM information_schema.schemata s;
--инфо по 
SELECT t.table_schema, t.table_name 
FROM information_schema."tables" t
WHERE t.table_schema = 'afisha'
ORDER BY t.table_name; 

SELECT table_name, column_name, data_type
FROM information_schema."columns" c 
WHERE c.table_schema = 'afisha'
ORDER BY c.table_name, c.ordinal_position;

--ключи _pkey(первичный) _fkey(внешний)
SELECT table_name, column_name, constraint_name 
FROM information_schema.key_column_usage 
WHERE table_schema = 'afisha'

--Количество строк
SELECT 'city' AS table_name, count(*) AS total_rows
FROM "data-analyst-afisha".afisha.city
UNION ALL 
SELECT 'events', count(*) AS total_rows
FROM "data-analyst-afisha".afisha.events
UNION ALL 
SELECT 'purchases', count(*) AS total_rows
FROM "data-analyst-afisha".afisha.purchases
UNION ALL 
SELECT 'regions', count(*) AS total_rows
FROM "data-analyst-afisha".afisha.regions
UNION ALL 
SELECT 'venues', count(*) AS total_rows
FROM "data-analyst-afisha".afisha.venues
---------------------------------------------------------------
--PURCHASES

SELECT count(p.event_id)
FROM afisha.purchases p 
GROUP BY p.order_id
ORDER BY count DESC
LIMIT 5

SELECT
	p.order_id,
	p.user_id,
	p.created_dt_msk,
	p.created_ts_msk,
	p.event_id,
	COUNT(*) OVER (PARTITION BY p.event_id),
	p.cinema_circuit,
	p.age_limit,
	p.currency_code,
	p.device_type_canonical,
	p.revenue,
	p.service_name,
	p.tickets_count,
	p.total
FROM
	afisha.purchases p
LIMIT 5

SELECT COUNT(DISTINCT p.user_id)
FROM afisha.purchases p;


SELECT p.age_limit,
	count(*) AS count_age
FROM purchases p 
GROUP BY age_limit 
ORDER BY count_age DESC;

SELECT COUNT(*) - COUNT(p.tickets_count)
FROM purchases p;

SELECT e.event_type_main ,
	count(*) AS count_type_main
FROM purchases p 
LEFT JOIN events e ON e.event_id = p.event_id 
GROUP BY  e.event_type_main  
ORDER BY count_type_main DESC;

SELECT device_type_canonical,
count(*) AS count_
FROM purchases p 
GROUP BY device_type_canonical
ORDER BY count_ DESC;

SELECT
	TO_CHAR(p.created_dt_msk, 'YYYY-MM') AS date
FROM
	purchases p
GROUP BY
	date;

SELECT p.currency_code 
FROM 
	purchases p
GROUP BY currency_code;

SELECT *, MAX(p.revenue) OVER () AS mamamamx, AVG(p.revenue) OVER () AS avgavgavg, stddev(p.revenue) OVER() AS stddev
FROM purchases p 
WHERE currency_code = 'rub'
ORDER BY p.revenue ASC;

SELECT avg(revenue)
FROM purchases
WHERE currency_code != 'rub';

SELECT p.service_name, count(order_id)
FROM purchases p 
GROUP BY p.service_name;

SELECT count(DISTINCT e.event_id) AS ev_id_count, count(DISTINCT e.event_name_code) AS ev_nme_code
FROM purchases p
LEFT JOIN events e ON e.event_id  = p.event_id;

SELECT count(DISTINCT c.city_id) AS count_city_id, count(DISTINCT c.region_id)
FROM purchases p 
LEFT JOIN events e ON e.event_id = p.event_id
LEFT JOIN city c ON e.city_id = c.city_id;

SELECT *,
	(p.created_dt_msk::date) - LAG(p.created_dt_msk::date) OVER (PARTITION BY user_id
ORDER BY
	p.created_dt_msk) AS days_since_prev
FROM
	afisha.purchases p
WHERE device_type_canonical = 'mobile' OR device_type_canonical = 'desktop'
ORDER BY p.user_id
LIMIT 10;


SELECT
	p.user_id,
	p.device_type_canonical,
	p.order_id,
	p.created_dt_msk AS order_dt,
	p.created_ts_msk AS order_ts,
	p.currency_code,
	p.revenue,
	p.tickets_count,
	(p.created_dt_msk::date) - LAG(p.created_dt_msk::date) OVER (PARTITION BY user_id
ORDER BY
	p.created_dt_msk) AS days_since_prev,
	p.event_id,
	e.event_name_code AS event_name,
	e.event_type_main,
	p.service_name,
	r.region_name,
	c.city_name
FROM
	afisha.purchases p
INNER JOIN afisha.events e ON
	e.event_id = p.event_id
LEFT JOIN afisha.city c ON
	c.city_id = e.city_id
LEFT JOIN afisha.regions r ON
	r.region_id = c.region_id
WHERE
	device_type_canonical IN ('mobile', 'desktop')
	AND e.event_type_main != 'фильм'
ORDER BY
	p.user_id
LIMIT 10;





