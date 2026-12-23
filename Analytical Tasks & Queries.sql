-- Order Rank Within Each Category Using ROW_NUMBER()
SELECT
	p.category,
	o.order_id, 
    o.customer_id, 
    (o.quantity * o.unit_price) AS total_order_value,
    ROW_NUMBER() OVER (
		PARTITION BY category 
        ORDER BY  (quantity * unit_price) DESC
        ) AS category_row_num
FROM
	products p
JOIN 
	orders o
    ON p.product_id = o.product_id
ORDER BY p.category, category_row_num;


-- Customer Spend Ranking Across using RANK()
SELECT
	customer_id, 
    SUM(quantity * unit_price) AS total_spend, 
    RANK() OVER(
		ORDER BY SUM(quantity * unit_price) DESC
        ) AS Spend_rank
FROM 
	Orders
GROUP BY 
	customer_id
ORDER BY 
	Spend_rank ASC;
