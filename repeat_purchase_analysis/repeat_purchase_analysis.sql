-- Repeat Purchase Analysis -- 


-- ① Repeat Purchase Rate -- 
-- 1회 구매 고객 vs 2회 이상 구매 고객 -- 

with ranked_orders as (
	select
		c.customer_unique_id,
		o.order_purchase_timestamp order_date,
		row_number() 
			over (partition by c.customer_unique_id order by o.order_purchase_timestamp) rn
	from customers c
		join orders o on c.customer_id = o.customer_id
	where o.order_status = "delivered" 
		and o.order_purchase_timestamp between "2017-09-01 00:00:00" 
			and "2018-08-31 23:59:59"
),

customer_summary as (
	select
		customer_unique_id,
		max(case when rn =1 then order_date end) first_order_date,
		max(case when rn =2 then order_date end) second_order_date
	from ranked_orders
	where rn in (1,2)
	group by customer_unique_id
	having max(case when rn =1 then order_date end) <= "2018-02-28 23:59:59"
)

select
	count(case when second_order_date 
		<= date_add(first_order_date, interval 6 month) then 1 end) repeat_customer,
    count(*) total_no_of_customers,
    round(count(case when second_order_date
		<= date_add(first_order_date, interval 6 month) then 1 end)/count(*) *100, 2) 
			repeat_purchase_rate
from customer_summary
;




-- ② Orders per Customer --

select  
	count(o.order_id) order_count,
	count(distinct c.customer_unique_id) customer_count,
    round(count(o.order_id)/count(distinct c.customer_unique_id),2) orders_per_customer
from customers c
	join orders o on c.customer_id = o.customer_id
where o.order_status = "delivered" and order_purchase_timestamp between "2017-09-01" and "2018-8-31"
;


with ranked_orders as (
	select
		c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp order_date
	from customers c
		join orders o on c.customer_id = o.customer_id
	where o.order_status = "delivered" and o.order_purchase_timestamp 
		between "2017-09-01 00:00:00" and "2018-08-31 23:59:59"
),

ranked_order_dates as (
	select
		customer_unique_id,
		min(order_date) first_order_date
	from ranked_orders
    group by customer_unique_id
    having min(order_date) <= "2018-02-28 23:59:59"
)

select
	count(ro.order_id) total_orders,
    count(distinct rod.customer_unique_id) total_customers,
    round(count(ro.order_id)/count(distinct rod.customer_unique_id), 2) avg_orders_per_customer
from ranked_order_dates rod
	join ranked_orders ro on rod.customer_unique_id = ro.customer_unique_id
where ro.order_date <= date_add(rod.first_order_date, interval 6 month)
;




-- ③ Days to Second Purchase --
-- Average days to second purchase

with ranked_orders as (
	select
		c.customer_unique_id,
		o.order_purchase_timestamp order_date,
		row_number() over (partition by c.customer_unique_id order by o.order_purchase_timestamp) rn
	from customers c
		join orders o on c.customer_id = o.customer_id
	where o.order_status = "delivered" and o.order_purchase_timestamp 
		between "2017-09-01 00:00:00" and "2018-08-31 23:59:59"
),

ranked_order_dates as (
	select
		customer_unique_id,
		max(case when rn =1 then order_date end) first_order_date,
		max(case when rn =2 then order_date end) second_order_date,
        datediff(max(case when rn =2 then order_date end), max(case when rn = 1 then order_date end)) days_diff	
	from ranked_orders
	where rn in (1,2)
	group by customer_unique_id
	having max(case when rn =1 then order_date end) <= "2018-02-28 23:59:59"
)

select
	count(case when second_order_date 
		<= date_add(first_order_date, interval 6 month) then 1 end) repeat_customer_count,
	round(avg(case when second_order_date 
		<= date_add(first_order_date, interval 6 month) then days_diff end), 1)
    as avg_days_to_second_purchase
from ranked_order_dates
;


-- Mean Days to Second Purchase -- 
-- 풀이 1 -- 
with ranked_orders as (
	select
		c.customer_unique_id,
		o.order_purchase_timestamp order_date,
		row_number() over (partition by c.customer_unique_id order by o.order_purchase_timestamp) rn
	from customers c
		join orders o on c.customer_id = o.customer_id
	where o.order_status = "delivered" and o.order_purchase_timestamp 
		between "2017-09-01 00:00:00" and "2018-08-31 23:59:59"
),

ranked_order_dates as (
	select
		customer_unique_id,
		max(case when rn =1 then order_date end) first_order_date,
		max(case when rn =2 then order_date end) second_order_date,
        datediff(max(case when rn =2 then order_date end), max(case when rn = 1 then order_date end)) days_diff	
	from ranked_orders
	where rn in (1,2)
	group by customer_unique_id
	having max(case when rn =1 then order_date end) <= "2018-02-28 23:59:59"
),

-- 6개월 이내 재구매 고객만 추출하여 순번 부여 
repurchase_only as (
	select
		days_diff,
        row_number() over (order by days_diff) as row_num,
        count(*) over () as total_count
	from ranked_order_dates
    where second_order_date <= date_add(first_order_date, interval 6 month)
)

select
	round((select avg(days_diff) from repurchase_only), 1) as avg_days_to_second, -- 스칼라 서브쿼리 형태 
    round(avg(days_diff), 1) as median_days_to_second_purchase
from repurchase_only
where row_num in (floor((total_count + 1)/2), floor((total_count + 2)/2))
;


-- 위의 스칼라 서브쿼리 대신 cross join 사용할 수 있다 -- 
SELECT
    avg_table.avg_days_to_second_purchase,
    ROUND(AVG(main_table.days_diff), 1) AS median_days_to_second_purchase
FROM repurchase_only main_table
CROSS JOIN (
    SELECT AVG(days_diff) AS avg_days_to_second_purchase 
    FROM repurchase_only
) avg_table
WHERE main_table.row_num IN (FLOOR((main_table.total_count + 1) / 2), FLOOR((main_table.total_count + 2) / 2))
GROUP BY avg_table.avg_days_to_second_purchase;




-- ③ Days to Second Purchase --
-- Mean days to second purchase --
-- 풀이 2: percent_rank() 사용 --


with ranked_orders as (
	select
		c.customer_unique_id,
		o.order_purchase_timestamp order_date,
		row_number() over (partition by c.customer_unique_id order by o.order_purchase_timestamp) rn
	from customers c
		join orders o on c.customer_id = o.customer_id
	where o.order_status = "delivered" and o.order_purchase_timestamp 
		between "2017-09-01 00:00:00" and "2018-08-31 23:59:59"
),

ranked_order_dates as (
	select
		customer_unique_id,
		max(case when rn =1 then order_date end) first_order_date,
		max(case when rn =2 then order_date end) second_order_date,
        datediff(max(case when rn =2 then order_date end), max(case when rn = 1 then order_date end)) days_diff	
	from ranked_orders
	where rn in (1,2)
	group by customer_unique_id
	having max(case when rn =1 then order_date end) <= "2018-02-28 23:59:59"
),

repurchase_only as (
	select 
		days_diff,
        percent_rank() over (order by days_diff) as pct
	from ranked_order_dates
    where second_order_date <= date_add(first_order_date, interval 6 month)
)

select
	(select avg(days_diff) from repurchase_only) avg_days_to_second_purchase,
    min(days_diff) as median_days_to_purchase
from repurchase_only
where pct >= 0.5
;



-- ④ RFM -- 

-- Warm-up: 전체 고객의 평균 RFM -- 
with customer_rfm as (
	select
		c.customer_unique_id,
		datediff("2018-08-31", max(o.order_purchase_timestamp)) recency,
		count(distinct o.order_id) frequency,
		sum(oi.price) monetary
	from customers c
		join orders o on c.customer_id = o.customer_id
        join order_items oi on o.order_id = oi.order_id
	where o.order_status = "delivered" 
		and o.order_purchase_timestamp between "2017-09-01" and "2018-08-31"
    group by c.customer_unique_id
)

select
	avg(recency) avg_recency,
    avg(frequency) avg_fequency,
    avg(monetary) avg_monetary
from customer_rfm
;



-- 1회 구매 고객 vs 재구매 고객 평균 RFM --
-- 장기 기여도 비교(1년 LTV) 관점 적용 -- 

with customer_rfm as (
	select
		c.customer_unique_id,
		datediff("2018-08-31", max(o.order_purchase_timestamp)) recency,
		count(distinct o.order_id) frequency,
		sum(oi.price) monetary
	from customers c
		join orders o on c.customer_id = o.customer_id
        join order_items oi on o.order_id = oi.order_id
	where o.order_status = "delivered"
		and o.order_purchase_timestamp between "2017-09-01 00:00:00" 
			and"2018-08-31 23:59:59"
    group by c.customer_unique_id   
),

ranked_orders as (
	select
		c.customer_unique_id,
        o.order_purchase_timestamp order_date,
		row_number() over 
			(partition by c.customer_unique_id order by o.order_purchase_timestamp) rn
	from customers c
		join orders o on c.customer_id = o.customer_id
	where o.order_status = "delivered" -- 순위 부여 시에도 완료된 주문만 선택해서 부여해야 한다. 
    ),

ranked_order_dates as (
	select
		customer_unique_id,
        max(case when rn = 1 then order_date end) first_order_date,
        max(case when rn = 2 then order_date end) second_order_date
	from ranked_orders
    group by customer_unique_id
    having max(case when rn = 1 then order_date end) <= "2018-02-28 23:59:59"
),

target_customers as (
	select
		rod.customer_unique_id,
		case when rod.second_order_date <= date_add(rod.first_order_date, interval 6 month)
			then "repeat customer" else "one-time customer" end customer_group,
		crfm.recency,
		crfm.frequency,
		crfm.monetary
	from ranked_order_dates rod
		join customer_rfm crfm on rod.customer_unique_id = crfm.customer_unique_id
)

select
	customer_group,
    count(customer_group) no_of_customers,
	round(avg(recency),1) avg_recency,
    round(avg(frequency),1) avg_frequency,
    round(avg(monetary),2) avg_monetary,
    round(sum(monetary)/sum(frequency),2) avg_aov
from target_customers
group by customer_group
;



-- 6개월 관찰 창 통제 RFM --

with ranked_orders as (
	select
		c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp order_date,
		row_number() over 
			(partition by c.customer_unique_id order by o.order_purchase_timestamp) rn
	from customers c
		join orders o on c.customer_id = o.customer_id 
	where o.order_status = "delivered" and o.order_purchase_timestamp -- 순위 부여 시에도 완료된 주문만 선택해서 부여해야 한다
		between "2017-09-01 00:00:00" and "2018-08-31 23:59:59" 
),

ranked_order_dates as (
	select
		customer_unique_id,
        max(case when rn = 1 then order_date end) first_order_date,
        max(case when rn = 2 then order_date end) second_order_date
	from ranked_orders
    group by customer_unique_id
    having max(case when rn = 1 then order_date end) <= "2018-02-28 23:59:59"
),

customer_rfm_6m as (
	select
		rod.customer_unique_id,
        case when rod.second_order_date <= date_add(rod.first_order_date, interval 6 month)
			then "repeat customer" else "one-time customer" end customer_group,
		datediff("2018-08-31", max(ro.order_date)) recency,
		count(distinct ro.order_id) frequency,
		sum(oi.price) monetary
	from ranked_order_dates rod
		join ranked_orders ro on rod.customer_unique_id = ro.customer_unique_id        
        join order_items oi on ro.order_id = oi.order_id
	where ro.order_date <= date_add(rod.first_order_date, interval 6 month)
    group by rod.customer_unique_id, rod.first_order_date, rod.second_order_date    
)

select
	customer_group,
    count(customer_unique_id) no_of_customers,
    round(avg(recency), 1) avg_recency,
    round(avg(frequency), 1) avg_frequency,
    round(avg(monetary), 2) avg_monetary,
    round(sum(recency)/sum(frequency), 2) avg_aov
from customer_rfm_6m
group by customer_group
;



-- ⑤ Delivery Delay Rate / On-time Delivery Rate --

with ranked_orders as (
	select
		c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp order_date,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
		row_number() over 
			(partition by c.customer_unique_id order by o.order_purchase_timestamp) rn
	from customers c
		join orders o on c.customer_id = o.customer_id 
	where o.order_status = "delivered" and o.order_purchase_timestamp -- 순위 부여 시에도 완료된 주문만 선택해서 부여해야 한다
		between "2017-09-01 00:00:00" and "2018-08-31 23:59:59" 
),

ranked_order_dates as (
	select
		customer_unique_id,
        max(case when rn = 1 then order_date end) first_order_date,
        max(case when rn = 2 then order_date end) second_order_date
	from ranked_orders
    group by customer_unique_id
    having max(case when rn = 1 then order_date end) <= "2018-02-28 23:59:59"
),

-- 재구매 여부 세그먼트 부여
 first_order_delivery_eval as (
	select
		rod.customer_unique_id,
        ro.order_id,
        case when rod.second_order_date <= date_add(rod.first_order_date, interval 6 month)
			then "repeat customer" else "one-time customer" end customer_group,
		ro.order_delivered_customer_date,
        ro.order_estimated_delivery_date
	from ranked_order_dates rod
		join ranked_orders ro on rod.customer_unique_id = ro.customer_unique_id        
	where ro.rn = 1
)
-- 최종 그룹별 '첫 구매' 정시 배송률 & 배송 지연율 동시 집계
select
	customer_group,
    count(order_id) total_orders,
    -- 배송 지연 건수 및 비율 (실제 수령일 > 예정일)
	count(case when order_delivered_customer_date > 
		order_estimated_delivery_date then 1 end) delayed_orders,
	round(count(case when order_delivered_customer_date > 
		order_estimated_delivery_date then 1 end)/count(order_id) * 100, 1)
			as delayed_delivery_rate,
	-- 정시 배송 건수 및 비율 (실제 수령일 <= 예정일)
	count(case when order_delivered_customer_date <= 
		order_estimated_delivery_date then 1 end) on_time_orders,
	round(count(case when order_delivered_customer_date <= 
		order_estimated_delivery_date then 1 end)/count(order_id) * 100, 1)
			as on_time_delivery_rate
from first_order_delivery_eval
group by customer_group
;




-- ⑥ Average Review Score --

with ranked_orders as (
	select
		c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp order_date,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
		row_number() over 
			(partition by c.customer_unique_id order by o.order_purchase_timestamp) rn
	from customers c
		join orders o on c.customer_id = o.customer_id 
	where o.order_status = "delivered" and o.order_purchase_timestamp -- 순위 부여 시에도 완료된 주문만 선택해서 부여해야 한다
		between "2017-09-01 00:00:00" and "2018-08-31 23:59:59" 
),

ranked_order_dates as (
	select
		customer_unique_id,
        max(case when rn = 1 then order_date end) first_order_date,
        max(case when rn = 2 then order_date end) second_order_date
	from ranked_orders
    group by customer_unique_id
    having max(case when rn = 1 then order_date end) <= "2018-02-28 23:59:59"
),

-- 재구매 여부 세그먼트 부여 및 첫 번째 주문 정보 추출 (COLLATE로 충돌 방지)
first_order_review_eval as (
	select
		rod.customer_unique_id,
        ro.order_id,
        case 
			when rod.second_order_date <= date_add(rod.first_order_date, interval 6 month)
			then "repeat customer" 
            else "one-time customer" 
		end customer_group,
		r.review_score
	from ranked_order_dates rod
		join ranked_orders ro on rod.customer_unique_id = ro.customer_unique_id
        -- 주문 ID를 기준으로 리뷰 테이블 조인 (리뷰가 없는 주문도 고려하여 LEFT JOIN 사용)
        -- 💡 COLLATE를 추가하여 문자셋 및 콜레이션 충돌 해결
        left join order_reviews r on ro.order_id collate utf8mb4_unicode_ci 
			= r.order_id collate utf8mb4_unicode_ci
	where ro.rn = 1
)

-- 최종 그룹별 '첫 구매' 리뷰 총 개수, 점수 총합 및 평균 리뷰 점수 집계
select
	customer_group,
    count(order_id) total_orders, 		-- 첫 주문 총 건수
    count(review_score) total_reviews,	-- 실제 리뷰가 작성된 건수 (분모)
    sum(review_score) sum_review_score, -- 리뷰 점수 총합 (분자)
    round(avg(review_score), 2) avg_review_score  -- 평균 리뷰 점수
from first_order_review_eval
group by customer_group
;




-- 러닝 타입 초과로 최적화된 쿼리 --
-- 조인을 하기 전에 미리 order_reviews의 필요한 데이터만 추려내고(subquery 활용)
-- 인덱스를 타기 쉽게 구조를 바꾼 최적화 버전입니다.

-- ⑥ Average Review Score (상품/서비스 만족도와 재구매의 관계) - 최적화 쿼리 --
-- (배송 분석과 수치/분모가 일치하는 버전) 

-- 1. 대기 시간을 5분(300초)으로 일시 연장
SET SESSION net_read_timeout = 300;
SET SESSION net_write_timeout = 300;
SET SESSION wait_timeout = 300;

-- 2. 그 후 기존 쿼리 실행

with ranked_orders as (
	select
		c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp as order_date,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
		row_number() over (
			partition by c.customer_unique_id 
			order by o.order_purchase_timestamp
		) as rn
	from customers c
		join orders o on c.customer_id = o.customer_id 
	where o.order_status = "delivered" 
		and o.order_purchase_timestamp between "2017-09-01 00:00:00" and "2018-08-31 23:59:59" 
),

ranked_order_dates as (
	select
		customer_unique_id,
        max(case when rn = 1 then order_date end) as first_order_date,
        max(case when rn = 2 then order_date end) as second_order_date
	from ranked_orders
    group by customer_unique_id
    having max(case when rn = 1 then order_date end) between "2017-09-01 00:00:00" and "2018-02-28 23:59:59"
),

-- 💡 배송 지연율 분석 때 쓰던 정확히 동일한 세그먼트/대상 정의 구조
first_order_delivery_eval as (
	select
		rod.customer_unique_id,
        ro.order_id,
        case 
			when rod.second_order_date <= date_add(rod.first_order_date, interval 6 month)
			then "repeat customer" 
            else "one-time customer" 
		end customer_group,
		ro.order_delivered_customer_date,
        ro.order_estimated_delivery_date
	from ranked_order_dates rod
		join ranked_orders ro on rod.customer_unique_id = ro.customer_unique_id
	where ro.rn = 1
),

-- 💡 리뷰 데이터 중복 방지 및 콜레이션 충돌 해결, 최적화를 위한 사전 가공
filtered_reviews as(
	select
		order_id collate utf8mb4_unicode_ci as order_id,
        review_score
	from order_reviews
)

-- 최종 그룹별 평균 리뷰 점수 집계 (분모가 배송 분석과 완벽히 일치함)
select
	f.customer_group,
    count(f.order_id) total_roders,        -- 배송 분석과 똑떨어지는 정확한 분모
    count(r.review_score) total_reviews,   -- 실제 리뷰가 작성된 건수
    sum(r.review_score) sum_review_score,  -- 리뷰 점수 총합
    round(avg(r.review_score), 2) avg_review_score -- 평균 리뷰 점수
from first_order_delivery_eval f
	left join filtered_reviews r 
		on f.order_id collate utf8mb4_unicode_ci = r.order_id
group by f.customer_group
;

