CREATE DATABASE travel_agensy

CREATE TABLE client (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(64) NOT NULL,
    last_name VARCHAR(64),
    phone_number CHAR(13) NOT NULL,
    passport_number VARCHAR(32) NOT NULL
);

CREATE TABLE tour (
    id SERIAL PRIMARY KEY,
    tour_name VARCHAR(64) NOT NULL,
    trip_purpose VARCHAR,
    price DECIMAL
);

CREATE TABLE country (
    id SERIAL PRIMARY KEY,
    country_name VARCHAR(64),
    price_visa DECIMAL
);

CREATE TABLE tour_country (
    tour_id INTEGER REFERENCES tour(id),
    country_id INTEGER REFERENCES country(id),
    PRIMARY KEY (tour_id, country_id)
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    date_sale DATE CHECK(date_sale <= CURRENT_DATE),
    client_id INTEGER REFERENCES client(id),
    tour_id INTEGER REFERENCES tour(id)
);

INSERT INTO client (id, first_name, last_name, phone_number, passport_number) VALUES
(2, 'Марія', 'Коваленко', '+380932345678', 'CD789012'),
(3, 'Іван', 'Бондаренко', '+380501234890', 'EF345678'),
(4, 'Наталія', 'Мельник', '+380731234567', 'GH901234'),
(5, 'Дмитро', 'Іваненко', '+380631112233', 'IJ567890');

INSERT INTO tour (id, tour_name, trip_purpose, price) VALUES
(1, 'Сонячна Іспанія', 'відпочинок', 25000.00),
(2, 'Тури в Єгипет', 'відпочинок', 18000.00),
(3, 'Паризькі канікули', 'екскурсія', 35000.00),
(4, 'Лікування в Чехії', 'лікування', 42000.00),
(5, 'Шоп-тур до Польщі', 'шоп-тур', 8500.00);

INSERT INTO country (id, country_name, price_visa) VALUES
(1, 'Іспанія', 1200.00),
(2, 'Єгипет', 800.00),
(3, 'Франція', 1200.00),
(4, 'Чехія', 1200.00),
(5, 'Польща', 0.00),
(6, 'Марокко', 600.00);

INSERT INTO tour_country (tour_id, country_id) VALUES
(1, 1), (1, 6),
(2, 2),
(3, 3),
(4, 4),
(5, 5);

INSERT INTO orders (id, date_sale, client_id, tour_id) VALUES
(1, '2025-03-15', 1, 1),
(2, '2025-03-20', 2, 2),
(3, '2025-04-01', 3, 3),
(4, '2025-04-05', 1, 5),
(5, '2025-04-10', 4, 4),
(6, '2025-04-12', 5, 1),
(7, '2025-04-15', 2, 3);


-- відобразити інформацію про замовлення конкретного клієнта
SELECT o.id AS order_id,                                                                                                                
         o.date_sale,                                                                                                                     
         c.first_name,                                                                                                                    
         c.last_name,                                                                                                                     
         t.tour_name,                                                                                                                   
         t.trip_purpose,
         t.price AS tour_price
  FROM orders AS o                                                                                                                        
  INNER JOIN client AS c ON o.client_id = c.id
  INNER JOIN tour AS t ON o.tour_id = t.id                                                                                                
  WHERE c.id = 1;


-- перелік турів, оформлених сьогодні
SELECT o.id AS order_id,                                                                                                                
         o.date_sale,                                                                                                                     
         c.first_name,
         c.last_name,                                                                                                                     
         t.tour_name,                                                                                                                     
         t.trip_purpose,
         t.price AS tour_price                                                                                                            
  FROM orders AS o
  INNER JOIN client AS c ON o.client_id = c.id
  INNER JOIN tour AS t ON o.tour_id = t.id
  WHERE o.date_sale = CURRENT_DATE; 

-- сумарна вартість замовлень кожного клієнта
SELECT c.id,                                                                                                                            
         c.first_name,                                                                                                                    
         c.last_name,
         SUM(t.price) AS total_spent                                                                                                      
  FROM orders AS o                                                                                                                        
  INNER JOIN client AS c ON o.client_id = c.id
  INNER JOIN tour AS t ON o.tour_id = t.id                                                                                                
  GROUP BY c.id, c.first_name, c.last_name;


-- перелік продажів за конкретний тиждень
SELECT o.id AS order_id,                                                                                                                
         o.date_sale,                                                                                                                     
         c.first_name,                                                                                                                    
         c.last_name,                                                                                                                     
         t.tour_name,                                                                                                                     
         t.price AS tour_price                                                                                                            
  FROM orders AS o                                                                                                                        
  INNER JOIN client AS c ON o.client_id = c.id
  INNER JOIN tour AS t ON o.tour_id = t.id                                                                                                
  WHERE o.date_sale BETWEEN '2025-04-01' AND '2025-04-07';

-- виручку за місяць (сума всіх замовлень за місяць)
SELECT SUM(price)
FROM orders AS o
INNER JOIN tour AS t ON o.tour_id = t.id
WHERE EXTRACT(MONTH FROM date_sale) = 4 AND EXTRACT(YEAR FROM date_sale) = 2026;

-- список клієнтів, які обслуговувалися цього місяця
SELECT DISTINCT c.first_name, c.last_name, c.phone_number                                                                             
  FROM client AS c                                                                                                                        
  INNER JOIN orders AS o ON o.client_id = c.id                                                                                            
  WHERE EXTRACT(MONTH FROM date_sale) = 4                                                                                                 
    AND EXTRACT(YEAR FROM date_sale) = 2026; 