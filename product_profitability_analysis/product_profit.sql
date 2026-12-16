-- Product Profitability Analysis --


-- 1. Total Revene, Total Profit & Profit Margin -- 






-- 2. 지표 연간 평균 산출

with base_data as (
	select
		p.product_subcategory,
        sum(case when s.order_status = "Completed" then oi.net_sales end) as total_net_sales,
        sum(case when s.order_status = "Completed" then oi.quantity end) as total_completed_quantity,
        sum(case when s.order_status = "Returned" then oi.quantity end) as total_returned_quantity,
        sum(case
				when s.order_status = "Completed" then oi.profit
				when s.order_status = "Pending" then oi.profit
				when s.order_status = "Cancelled" then oi.profit
				when s.order_status = "Returned" 
					and s.return_reason in ("Defective Product", "Damaged Product") then - oi.product_cost
				else 0
			end) as total_adjusted_profit,
		sum(case when s.order_status = "Completed" then oi.discount_amount end) as total_discount_amount,
        sum(case when s.order_status = "Completed" then oi.gross_sales end) as total_gross_sales,
        sum(case when s.order_status = "Completed" then oi.product_cost end) as total_product_cost
	from order_items oi
		join sales s on oi.order_id = s.order_id
        join products p on oi.product_id = p.product_id
	where s.order_date between "2025-01-01" and "2025-12-31"
    group by p.product_subcategory
)

select
	product_subcategory,
    total_net_sales,
    total_completed_quantity as quantity_sold,
    total_adjusted_profit as total_profit,
    round(total_adjusted_profit/total_net_sales * 100, 2) as profit_margin,
    round(total_discount_amount/total_gross_sales * 100, 2) as discount_rate,
    round(total_returned_quantity/(total_returned_quantity + total_completed_quantity) * 100, 2) as return_rate,
    round(total_product_cost/total_net_sales * 100, 2) as cost_of_sales_percentage
from base_data
order by total_net_sales desc, total_profit desc
;

-- where product_subcategory in ("Smartphones", "TVs", "Smart Watches", "Bracelets", "Watches")



-- 2-1 전체 연간 평균 

with base_data as (
	select
        sum(case when s.order_status = "Completed" then oi.net_sales end) as total_net_sales,
        sum(case when s.order_status = "Completed" then oi.quantity end) as total_completed_quantity,
        sum(case when s.order_status = "Returned" then oi.quantity end) as total_returned_quantity,
        sum(case
				when s.order_status = "Completed" then oi.profit
				when s.order_status = "Pending" then oi.profit
				when s.order_status = "Cancelled" then oi.profit
				when s.order_status = "Returned" 
					and s.return_reason in ("Defective Product", "Damaged Product") then - oi.product_cost
				else 0
			end) as total_adjusted_profit,
		sum(case when s.order_status = "Completed" then oi.discount_amount end) as total_discount_amount,
        sum(case when s.order_status = "Completed" then oi.gross_sales end) as total_gross_sales,
        sum(case when s.order_status = "Completed" then oi.product_cost end) as total_product_cost
	from order_items oi
		join sales s on oi.order_id = s.order_id
        join products p on oi.product_id = p.product_id
	where s.order_date between "2025-01-01" and "2025-12-31"
)

select
    total_net_sales,
    total_completed_quantity as quantity_sold,
    total_adjusted_profit as total_profit,
    round(total_adjusted_profit/total_net_sales * 100, 2) as profit_margin,
    round(total_discount_amount/total_gross_sales * 100, 2) as discount_rate,
    round(total_returned_quantity/(total_returned_quantity + total_completed_quantity) * 100, 2) as return_rate,
    round(total_product_cost/total_net_sales * 100, 2) as cost_of_sales_percentage
from base_data
order by total_net_sales desc, total_profit desc
;




-- 2-2 전체 연간 평균

with base_data as (
	select
		p.product_subcategory,
        sum(case when s.order_status = "Completed" then oi.net_sales end) as total_net_sales,
        sum(case when s.order_status = "Completed" then oi.quantity end) as total_completed_quantity,
        sum(case when s.order_status = "Returned" then oi.quantity end) as total_returned_quantity,
        sum(case
				when s.order_status = "Completed" then oi.profit
				when s.order_status = "Pending" then oi.profit
				when s.order_status = "Cancelled" then oi.profit
				when s.order_status = "Returned" 
					and s.return_reason in ("Defective Product", "Damaged Product") then - oi.product_cost
				else 0
			end) as total_adjusted_profit,
		sum(case when s.order_status = "Completed" then oi.discount_amount end) as total_discount_amount,
        sum(case when s.order_status = "Completed" then oi.gross_sales end) as total_gross_sales,
        sum(case when s.order_status = "Completed" then oi.product_cost end) as total_product_cost
	from order_items oi
		join sales s on oi.order_id = s.order_id
        join products p on oi.product_id = p.product_id
	where s.order_date between "2025-01-01" and "2025-12-31"
    group by p.product_subcategory
)

select
    round(avg(total_net_sales),2) as avg_total_net_sales,
    round(avg(total_completed_quantity),2) as avg_quantity_sold,
    round(avg(total_adjusted_profit),2) as avg_total_profit
from base_data
order by avg_total_net_sales desc, avg_total_profit desc
;




-- 참고: 월별 집계, 반품을 반영한 profit 처리
with base_data as (
	select
		p.product_subcategory,
        date_format(s.order_date, "%Y-%m-01") as month,
        sum(case when s.order_status = "Completed" then oi.net_sales end) as total_net_sales,
        sum(case when s.order_status = "Completed" then oi.quantity end) as total_completed_quantity,
        sum(case when s.order_status = "Returned" then oi.quantity end) as total_returned_quantity,
        sum(case
				when s.order_status = "Completed" then oi.profit
				when s.order_status = "Pending" then oi.profit
				when s.order_status = "Cancelled" then oi.profit
				when s.order_status = "Returned" 
					and s.return_reason in ("Defective Product", "Damaged Product") then - oi.product_cost
				else 0
			end) as total_adjusted_profit,
		sum(case when s.order_status = "Completed" then oi.discount_amount end) as total_discount_amount,
        sum(case when s.order_status = "Completed" then oi.gross_sales end) as total_gross_sales,
        sum(case when s.order_status = "Completed" then oi.product_cost end) as total_product_cost
	from order_items oi
		join sales s on oi.order_id = s.order_id
        join products p on oi.product_id = p.product_id
	where s.order_date between "2025-01-01" and "2025-12-31"
    group by p.product_subcategory, date_format(s.order_date, "%Y-%m-01")	
)


-- 2) 월별 순매출, 총이익, 이익률, 할인율, 반품률, 원가 비중 재표 산출 
select
	product_subcategory,
    month,
    total_net_sales,
    total_completed_quantity as quantity_sold,
    total_adjusted_profit as total_profit,
    round(total_adjusted_profit/total_net_sales * 100, 2) as profit_margin,
    round(total_discount_amount/total_gross_sales * 100, 2) as discount_rate,
    round(total_returned_quantity/(total_returned_quantity + total_completed_quantity) * 100, 2) as return_rate,
    round(total_product_cost/total_net_sales * 100, 2) as cost_of_sales_percentage
from base_data
order by product_subcategory, month
;

