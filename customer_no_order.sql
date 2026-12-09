create database food_db;
use food_db;
select * from customers_no_orders;
show create table customers_no_orders;
/* CREATE TABLE `customers_no_orders` (
   `Customer_ID` text,
   `Gender` text,
   `Age_Group` text,
   `customer_city` text,
   `Customer_Type` text,
   `Total_Orders` bigint DEFAULT NULL,
   `Average_Spend` bigint DEFAULT NULL,
   `Preferred_Cuisine` text
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci */
--  city that has highest churn customer
SELECT customer_city, churn_count
FROM (
    SELECT 
        customer_city,
        COUNT(*) AS churn_count
    FROM Customers_no_orders
    GROUP BY customer_city
) AS city_churn
ORDER BY churn_count DESC
limit 1;
--  customer type wise churn customer
SELECT 
    Customer_Type,
    COUNT(*) AS Churn_Customer_Count
FROM Customers_no_orders
GROUP BY Customer_Type
ORDER BY Churn_Customer_Count DESC;
--  Age wise churn customer
SELECT 
    Age_Group,
    COUNT(*) AS Churn_Customer_Count
FROM Customers_no_orders
GROUP BY Age_Group
ORDER BY Churn_Customer_Count DESC;
--  gender wise churn customer
SELECT 
    Gender,
    COUNT(*) AS Churn_Customer_Count
FROM Customers_no_orders
GROUP BY Gender
ORDER BY Churn_Customer_Count DESC;
--  preferred cusine churn customer
SELECT 
    Preferred_Cuisine,
    COUNT(*) AS Churn_Customer_Count
FROM Customers_no_orders
GROUP BY Preferred_Cuisine
ORDER BY Churn_Customer_Count DESC;
--  Top 3 highest spend churn customer 
CREATE VIEW Top_Churn_Customers AS
SELECT 
    Customer_ID,
    Gender,
    Age_Group,
    customer_city,
    Customer_Type,
    Total_Orders,
    Average_Spend,
    Preferred_Cuisine
FROM Customers_no_orders
ORDER BY Average_Spend DESC;
SELECT *
FROM Top_Churn_Customers
LIMIT 3;
--  Top 3 most ordered churn customer 
CREATE VIEW Top_Order_Churn_Customers AS
SELECT 
    Customer_ID,
    Gender,
    Age_Group,
    customer_city,
    Customer_Type,
    Total_Orders,
    Average_Spend,
    Preferred_Cuisine
FROM Customers_no_orders
ORDER BY Total_Orders DESC;

SELECT *
FROM Top_Order_Churn_Customers
LIMIT 3;

DELIMITER //

CREATE PROCEDURE Check_Churn_Status(IN input_customer_id VARCHAR(20))
BEGIN
    DECLARE customer_exists INT;

    SELECT COUNT(*) INTO customer_exists
    FROM Customers_no_orders
    WHERE Customer_ID = input_customer_id;

    IF customer_exists > 0 THEN
        SELECT 
            input_customer_id AS Customer_ID,
            'Churn Customer' AS Status;
    ELSE
        SELECT 
            input_customer_id AS Customer_ID,
            'Regular Customer' AS Status;
    END IF;

END //

DELIMITER ;
CALL Check_Churn_Status('C01267'); -- C19112

DELIMITER //

CREATE TRIGGER Remove_From_Inactive
AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
    DELETE FROM Customers_no_orders
    WHERE Customer_ID = NEW.Customer_ID;
END //

DELIMITER ;

SHOW TABLES;
CREATE TABLE Orders (
    Order_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID VARCHAR(20),
    Order_Date DATE,
    Amount DECIMAL(10,2)
);
DELIMITER //

CREATE TRIGGER Remove_From_Inactive
AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
    DELETE FROM Customers_no_orders
    WHERE Customer_ID = NEW.Customer_ID;
END //

DELIMITER ;

START TRANSACTION;

UPDATE customers_no_orders
SET Total_Orders = Total_Orders + 1
WHERE Customer_ID = 'C00014';

DELETE FROM customers_no_orders
WHERE Customer_ID = 'C00014';

COMMIT;