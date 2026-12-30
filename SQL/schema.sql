CREATE DATABASE logitrack;
USE logitrack;


CREATE TABLE warehouses (
    warehouse_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    capacity INT
);

CREATE TABLE drivers(
driver_id INT PRIMARY KEY,
name VARCHAR(100),
experience INT,
rating DECIMAL(3,2),
join_date DATE
);

CREATE TABLE vehicles(
vehicle_id INT PRIMARY KEY,
vehicle_type VARCHAR(50),
capacity_kg INT,
fuel_type VARCHAR(50),
status VARCHAR(50)
);

CREATE TABLE routes (
    route_id INT PRIMARY KEY,
    origin_city VARCHAR(100),
    dest_city VARCHAR(100),
    distance_km INT,
    route_type VARCHAR(50)
);


CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY,
    warehouse_id INT,
    driver_id INT,
    vehicle_id INT,
    route_id INT,
    shipment_dt DATETIME,
    weight_kg DECIMAL(10,2),
    priority VARCHAR(50),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id),
    FOREIGN KEY (route_id) REFERENCES routes(route_id)
);

CREATE TABLE deliveries (
    delivery_id INT PRIMARY KEY,
    shipment_id INT,
    actual_dt DATETIME,
    status VARCHAR(50),
    delay_hours DECIMAL(6,2),
    FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id)
);

CREATE TABLE feedback (
    feedback_id INT PRIMARY KEY,
    delivery_id INT,
    rating INT,
    comment VARCHAR(255),
    feedback_dt DATE,
    FOREIGN KEY (delivery_id) REFERENCES deliveries(delivery_id)
);
