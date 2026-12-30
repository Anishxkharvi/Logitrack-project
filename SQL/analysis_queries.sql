USE logitrack;

-- Query 1: Delivery success rate
SELECT
    COUNT(*) AS total_shipments,
    SUM(CASE WHEN status = 'Delivered' THEN 1 ELSE 0 END) AS delivered,
    ROUND(SUM(CASE WHEN status = 'Delivered' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS success_rate_pct
FROM deliveries;

-- Query 2: Delivery status distribution
SELECT
    status,
    COUNT(*) AS shipments,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM deliveries), 2) AS percentage
FROM deliveries
GROUP BY status
ORDER BY shipments DESC;

-- Query 3: Top 10 routes by delay rate
SELECT
    r.origin_city,
    r.dest_city,
    COUNT(*) AS shipments,
    ROUND(AVG(CASE WHEN d.delay_hours > 0 THEN 1 ELSE 0 END) * 100, 2) AS delay_rate_pct,
    ROUND(AVG(d.delay_hours), 2) AS avg_delay_hours
FROM shipments s
JOIN routes r ON s.route_id = r.route_id
JOIN deliveries d ON s.shipment_id = d.shipment_id
GROUP BY r.origin_city, r.dest_city
HAVING COUNT(*) >= 10
ORDER BY delay_rate_pct DESC
LIMIT 10;



-- Query 4: Driver experience level vs performance
SELECT
    CASE
        WHEN dr.experience <= 5 THEN 'Junior'
        WHEN dr.experience <= 12 THEN 'Mid'
        ELSE 'Senior'
    END AS experience_level,
    COUNT(*) AS shipments,
    ROUND(AVG(CASE WHEN d.delay_hours > 0 THEN 1 ELSE 0 END) * 100, 2) AS delay_rate_pct,
    ROUND(AVG(d.delay_hours), 2) AS avg_delay_hours,
    ROUND(AVG(f.rating), 2) AS avg_customer_rating
FROM shipments s
JOIN drivers dr ON s.driver_id = dr.driver_id
JOIN deliveries d ON s.shipment_id = d.shipment_id
JOIN feedback f ON d.delivery_id = f.delivery_id
GROUP BY experience_level;


-- Query 5: Vehicle type performance
SELECT
    v.vehicle_type,
    COUNT(*) AS shipments,
    ROUND(AVG(CASE WHEN d.delay_hours > 0 THEN 1 ELSE 0 END) * 100, 2) AS delay_rate_pct,
    ROUND(AVG(d.delay_hours), 2) AS avg_delay_hours,
    ROUND(AVG(s.weight_kg / v.capacity_kg * 100), 2) AS avg_load_pct
FROM shipments s
JOIN vehicles v ON s.vehicle_id = v.vehicle_id
JOIN deliveries d ON s.shipment_id = d.shipment_id
GROUP BY v.vehicle_type;




-- Query 6: Warehouse performance ranking
SELECT
    w.name AS warehouse_name,
    w.city,
    COUNT(*) AS shipments,
    ROUND(AVG(CASE WHEN d.delay_hours > 0 THEN 1 ELSE 0 END) * 100, 2) AS delay_rate_pct,
    ROUND(AVG(d.delay_hours), 2) AS avg_delay_hours,
    ROUND(AVG(f.rating), 2) AS avg_customer_rating
FROM shipments s
JOIN warehouses w ON s.warehouse_id = w.warehouse_id
JOIN deliveries d ON s.shipment_id = d.shipment_id
JOIN feedback f ON d.delivery_id = f.delivery_id
GROUP BY w.name, w.city
ORDER BY delay_rate_pct ASC;



-- Query 7: Monthly shipment and delay trend
SELECT
    MONTH(s.shipment_dt) AS shipment_month,
    MONTHNAME(s.shipment_dt) AS month_name,
    COUNT(*) AS shipments,
    ROUND(AVG(CASE WHEN d.delay_hours > 0 THEN 1 ELSE 0 END) * 100, 2) AS delay_rate_pct,
    ROUND(AVG(d.delay_hours), 2) AS avg_delay_hours
FROM shipments s
JOIN deliveries d ON s.shipment_id = d.shipment_id
GROUP BY shipment_month, month_name
ORDER BY shipment_month;



-- Query 8: Priority vs performance
SELECT
    s.priority,
    COUNT(*) AS shipments,
    ROUND(AVG(CASE WHEN d.delay_hours > 0 THEN 1 ELSE 0 END) * 100, 2) AS delay_rate_pct,
    ROUND(AVG(d.delay_hours), 2) AS avg_delay_hours,
    ROUND(AVG(f.rating), 2) AS avg_customer_rating
FROM shipments s
JOIN deliveries d ON s.shipment_id = d.shipment_id
JOIN feedback f ON d.delivery_id = f.delivery_id
GROUP BY s.priority;



-- Query 9: Top 10 drivers by customer rating
SELECT
    dr.name AS driver_name,
    dr.experience,
    COUNT(*) AS shipments,
    ROUND(AVG(CASE WHEN d.delay_hours > 0 THEN 1 ELSE 0 END) * 100, 2) AS delay_rate_pct,
    ROUND(AVG(f.rating), 2) AS avg_customer_rating
FROM shipments s
JOIN drivers dr ON s.driver_id = dr.driver_id
JOIN deliveries d ON s.shipment_id = d.shipment_id
JOIN feedback f ON d.delivery_id = f.delivery_id
GROUP BY dr.driver_id, dr.name, dr.experience
HAVING COUNT(*) >= 20
ORDER BY avg_customer_rating DESC
LIMIT 10;



-- Query 10: Customer rating by delivery status
SELECT
    d.status,
    COUNT(*) AS shipments,
    ROUND(AVG(f.rating), 2) AS avg_customer_rating,
    ROUND(AVG(d.delay_hours), 2) AS avg_delay_hours
FROM deliveries d
JOIN feedback f ON d.delivery_id = f.delivery_id
GROUP BY d.status
ORDER BY avg_customer_rating DESC;