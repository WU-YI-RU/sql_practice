use mydb

create table products(
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) not null,
    stock int not null DEFAULT 0
);

insert into products (product_name,price,stock) VALUES
('iPhone 15', 29900.00, 100),
('MacBook Air', 35900.00, 50),
('iPad Air', 19900.00, 80);

USE mydb;

CREATE TABLE inventory_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    action_type VARCHAR(20) NOT NULL,
    quantity INT NOT NULL,
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


USE mydb;

-- 插入第一筆：iPhone 15 (1號商品) 進貨 100 件
INSERT INTO inventory_log (product_id, action_type, quantity) VALUES
(1, 'RESTOCK', 100),
(2, 'DEDUCT', 5),
(3, 'DEDUCT', 2);

SHOW TABLES;
SELECT * FROM products;
DESCRIBE inventory_log;