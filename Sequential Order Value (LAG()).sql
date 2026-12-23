-- Extract Previous Row Values Using LAG
USE retailedge;
SELECT
	order_id, 
    order_date, 
    (quantity * unit_price) AS order_value,
	LAG(quantity * unit_price) OVER (
		ORDER BY order_date ASC) AS previous_order_value
FROM orders
ORDER BY order_date ASC;



-- Calculate Rate of Change Between Consecutive Values
SELECT
	order_id, 
    order_date, 
    (quantity * unit_price) AS order_value,
	LAG(quantity * unit_price) OVER (
		ORDER BY order_date ASC) AS previous_order_value,
	-- Percentage change from previous_order_value to order_value:
     ROUND( 
		(
		((quantity * unit_price) - LAG(quantity * unit_price) OVER (ORDER BY order_date ASC)) 
		/ LAG(quantity * unit_price) OVER (ORDER BY order_date ASC)) * 100, 2
        ) AS rate_of_change
FROM orders
ORDER BY order_date ASC;