USE mydb;

CREATE TABLE orders_large (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    order_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
-- 試圖直接將現有的 orders_large 改為按年份分區
-- 注意：外鍵約束會阻止我們刪除，所以要先暫時關閉外鍵檢查
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS orders_large;
SET FOREIGN_KEY_CHECKS = 1;


SHOW TABLES;
DESCRIBE orders_large;

USE mydb;

#查詢特定日期範圍的訂單統計
SELECT * FROM orders_large 
WHERE customer_id = 8633;

#查詢特定日期範圍的訂單統計
select
count(order_id) as total_orders,
sum(amount) as total_amount
from orders_large
WHERE order_date BETWEEN '2024-01-01' and '2024-1-31';

#按狀態統計訂單數量和金額
SELECT 
    status,
    COUNT(*) AS order_count,
    SUM(amount) AS total_amount
FROM orders_large
GROUP BY status;

#查詢金額最高的訂單
SELECT order_id, customer_id, amount, order_date
FROM orders_large
ORDER BY amount DESC
LIMIT 6;


USE mydb;

-- 確保乾淨，再次確認舊表已清空
DROP TABLE IF EXISTS orders_large;

-- 建立完美的「分區演進版」表格（移除了 FOREIGN KEY 欄位約束）
CREATE TABLE orders_large (
    order_id INT AUTO_INCREMENT,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    order_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    PRIMARY KEY (order_id, order_date) -- 複合主鍵，滿足分區限制
)
PARTITION BY RANGE COLUMNS(order_date) (
    PARTITION p2023 VALUES LESS THAN ('2024-01-01'),
    PARTITION p2024 VALUES LESS THAN ('2025-01-01'),
    PARTITION p2025 VALUES LESS THAN ('2026-01-01'),
    PARTITION p_future VALUES LESS THAN (MAXVALUE)
);