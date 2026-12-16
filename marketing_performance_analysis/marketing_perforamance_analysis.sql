-- Marekting Performance Analysis -- 
-- 핵심 지표 4개 -- 


-- 1. CRC (Customer Retention Cost, 고객 유지 비용) -- 
-- 기간: 2025-01-01~12-31 동안 매월 집계
-- 정의: 매월 기존 고객을 유지하는 데 소요된 마케팅 비용
-- 공식: 기존 고객 타겟 광고비 / 기존 고객수
-- order_status = 'completed’: 광고비 책정할 때는 주문의 상태와 관계없이 모두 집계

WITH base_data AS (
    -- 1) 기본 필터링 (유료 마케팅 채널 ad_spend > 0, Loyal/Returning)
    -- * 광고비와 고객 수 모두 주문 상태(order_status)와 무관하게 집계
    SELECT 
        customer_id,
        customer_type,
        DATE_FORMAT(order_date, '%Y-%m-01') AS month,
        ad_spend
    FROM sales_analytics
    WHERE order_date >= '2025-01-01' 
      AND order_date <= '2025-12-31'
      AND customer_type IN ('Loyal', 'Returning')
      AND ad_spend > 0
),
monthly_metrics AS (
    -- 2) 세그먼트별 월별 총 광고비 합계 및 고유 고객 수(DISTINCT) 집계
    SELECT 
        customer_type,
        month,
        SUM(ad_spend) AS total_spend,
        COUNT(DISTINCT customer_id) AS customer_count
    FROM base_data
    GROUP BY customer_type, month
),
segment_monthly_crc AS (
    -- 3) 각 세그먼트별 월별 CRC 산출 (분모가 0일 경우 NULL 처리)
    SELECT 
        customer_type,
        month,
        CASE 
            WHEN customer_count = 0 THEN NULL 
            ELSE total_spend / customer_count 
        END AS crc
    FROM monthly_metrics
)
-- 4) 1~12월 피벗 가공 (Loyal, Returning 세그먼트별 월별 추이)
SELECT 
    customer_type AS "segment",
    ROUND(SUM(CASE WHEN month = '2025-01-01' THEN crc END), 2) AS "1월",
    ROUND(SUM(CASE WHEN month = '2025-02-01' THEN crc END), 2) AS "2월",
    ROUND(SUM(CASE WHEN month = '2025-03-01' THEN crc END), 2) AS "3월",
    ROUND(SUM(CASE WHEN month = '2025-04-01' THEN crc END), 2) AS "4월",
    ROUND(SUM(CASE WHEN month = '2025-05-01' THEN crc END), 2) AS "5월",
    ROUND(SUM(CASE WHEN month = '2025-06-01' THEN crc END), 2) AS "6월",
    ROUND(SUM(CASE WHEN month = '2025-07-01' THEN crc END), 2) AS "7월",
    ROUND(SUM(CASE WHEN month = '2025-08-01' THEN crc END), 2) AS "8월",
    ROUND(SUM(CASE WHEN month = '2025-09-01' THEN crc END), 2) AS "9월",
    ROUND(SUM(CASE WHEN month = '2025-10-01' THEN crc END), 2) AS "10월",
    ROUND(SUM(CASE WHEN month = '2025-11-01' THEN crc END), 2) AS "11월",
    ROUND(SUM(CASE WHEN month = '2025-12-01' THEN crc END), 2) AS "12월"
FROM segment_monthly_crc
GROUP BY customer_type
ORDER BY 
	CASE customer_type 
		WHEN 'Loyal' THEN 1 
        WHEN 'Returning' THEN 2 
        ELSE 3 
	END
;




-- 2. 세그먼트별 ROAS (Loyal ROAS vs Returning ROAS)
-- 정의: 광고비 대비 발생한 매출 비율
-- 공식: 세그먼트별 기존 고객이 발생시킨 매출 / 기존 고객 타겟 광고비

WITH customer_anchor AS (
    -- 1. 2025년 1~6월 사이 첫 재구매를 완료한 고객의 최초 재구매 시점과 세그먼트 고정 (중복 방지)
    SELECT 
        sub.customer_id,
        sub.customer_type,
        sub.cohort_start_date,
        DATE_FORMAT(sub.cohort_start_date, '%Y-%m-01') AS cohort_month
    FROM (
        SELECT 
            customer_id,
            customer_type,
            order_date AS cohort_start_date,
            ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date ASC, order_time ASC) AS rn
        FROM sales_analytics
        WHERE order_date BETWEEN '2025-01-01' AND '2025-06-30'
          AND order_status = 'Completed'
          AND customer_type IN ('Loyal', 'Returning')
    ) sub
    WHERE sub.rn = 1
),
cohort_performance AS (
    -- 2. 각 코호트 고객별로 '기준일 ~ 이후 6개월간' 발생한 완료 매출(net_sales)과 해당 기간 발생한 광고비(ad_spend) 집계
    SELECT 
        ca.customer_id,
        ca.customer_type,
        ca.cohort_month,
        SUM(sa.net_sales) AS total_revenue,
        SUM(sa.ad_spend) AS total_ad_spend
    FROM sales_analytics sa 
    JOIN customer_anchor ca ON sa.customer_id = ca.customer_id
    WHERE sa.order_date >= ca.cohort_start_date
      AND sa.order_date < DATE_ADD(ca.cohort_start_date, INTERVAL 6 MONTH)
      AND sa.order_status = 'Completed'
    GROUP BY ca.customer_id, ca.customer_type, ca.cohort_month
),
monthly_cohort_roas AS (
    -- 3. 월별 코호트, 세그먼트별 ROAS 산출 (6개월간 총 매출 합 / 6개월간 총 광고비 합)
    SELECT 
        customer_type,
        cohort_month,
        SUM(total_revenue) / NULLIF(SUM(total_ad_spend), 0) AS roas
    FROM cohort_performance
    GROUP BY customer_type, cohort_month
),
segment_weighted_avg_roas AS (
    -- 4. 우측 '평균' 열을 위한 세그먼트별 전체 기간 가중 평균 ROAS 산출 (전체 매출 합 / 전체 광고비 합)
    SELECT 
        customer_type,
        SUM(total_revenue) / NULLIF(SUM(total_ad_spend), 0) AS weighted_avg_roas
    FROM cohort_performance
    GROUP BY customer_type
),
pivot_data AS (
    -- 5. 1~6월 코호트 및 '평균' 열 피벗 가공 (Loyal, Returning 세그먼트)
    SELECT 
        m.customer_type AS "세그먼트",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-01-01' THEN m.roas END), 2) AS "1월 재구입 코호트",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-02-01' THEN m.roas END), 2) AS "2월",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-03-01' THEN m.roas END), 2) AS "3월",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-04-01' THEN m.roas END), 2) AS "4월",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-05-01' THEN m.roas END), 2) AS "5월",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-06-01' THEN m.cohort_month END), 2) AS "6월", -- (수정) m.roas로 매핑
        ROUND(w.weighted_avg_roas, 2) AS "평균"
    FROM monthly_cohort_roas m
    JOIN segment_weighted_avg_roas w ON m.customer_type = w.customer_type
    GROUP BY m.customer_type, w.weighted_avg_roas
)
SELECT * 
FROM pivot_data
ORDER BY CASE WHEN "세그먼트" = 'Loyal' THEN 1 WHEN "세그먼트" = 'Returning' THEN 2 ELSE 3 END
;



-- 3. 고객 세그먼트별 LTV (Loyeal vs Returning 가치 비교)
-- 정의: 기존 코호트 고객이, 2025-1-1~6-30 사이 재구매를 하고 이후 6개월 동안 결제한 총 매출. 
-- 예를 들어 2025년 5월 15일에 재구매를 한 기존 고객이라면, "해당 재구매 시점(5/15)부터 
-- 이후 6개월간(11/15까지)의 누적 매출액"
-- 공식: LTV 총 합 / 해당 코호트 기존 고객 수 합
-- 평균: 가중 평균


-- 1) 2025년 1~6월 사이 재구매를 완료한 고객의 최초 재구매 시점을 코호트 기준일(Anchor Date)로 설정
with customer_anchor as (
    -- 고객별로 1~6월 기간 내 '최초 재구매 일자'를 구하고, 그 시점의 customer_type을 정확히 매핑
    select 
        sub.customer_id,
        sub.customer_type,
        sub.cohort_start_date,
        date_format(sub.cohort_start_date, "%Y-%m-01") as cohort_month
    from (
        select 
            customer_id,
            customer_type,
            order_date as cohort_start_date,
            row_number() over (partition by customer_id order by order_date asc, order_time asc) as rn
        from sales_analytics
        where order_date between "2025-01-01" and "2025-06-30"
          and order_status = "Completed"
          and customer_type in ("Loyal", "Returning")
    ) sub
    where sub.rn = 1 -- 가장 첫 번째 재구매 건의 세그먼트만 채택
),

-- 2) 각 고객별로 코호트 기준일로부터 이후 정확히 6개월간 발생한 완료 누적 매출(LTV) 계산
customer_ltv as (
	select
		sa.customer_id,
        ca.customer_type,
        ca.cohort_month,
        sum(sa.net_sales) customer_total_ltv
	from sales_analytics sa 
		join customer_anchor ca on sa.customer_id = ca.customer_id
	where sa.order_date >= ca.cohort_start_date
		and sa.order_date < date_add(ca.cohort_start_date, interval 6 month)
		and sa.order_status = "Completed"
	group by sa.customer_id, ca.customer_type, ca.cohort_month
),

monthly_cohort_metrics AS (
    -- 3. 코호트 월별, 세그먼트별 평균 LTV 산출 (총 LTV 합 / 해당 코호트 고유 고객 수)
    SELECT 
        customer_type,
        cohort_month,
        SUM(customer_total_ltv) / COUNT(DISTINCT customer_id) AS avg_ltv
    FROM customer_ltv
    GROUP BY customer_type, cohort_month
),
segment_weighted_avg AS (
    -- 4. 우측 '평균' 열을 위한 세그먼트별 전체 기간 가중 평균 LTV 산출 (전체 LTV 총합 / 전체 고객수 총합)
    SELECT 
        customer_type,
        SUM(customer_total_ltv) / COUNT(DISTINCT customer_id) AS weighted_avg_ltv
    FROM customer_ltv
    GROUP BY customer_type
),
pivot_data AS (
    -- 5. 1~6월 코호트 및 '평균' 열 피벗 가공 (Loyal, Returning 세그먼트)
    SELECT 
        m.customer_type AS "세그먼트",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-01-01' THEN m.avg_ltv END), 2) AS "1월 재구입 코호트",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-02-01' THEN m.avg_ltv END), 2) AS "2월",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-03-01' THEN m.avg_ltv END), 2) AS "3월",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-04-01' THEN m.avg_ltv END), 2) AS "4월",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-05-01' THEN m.avg_ltv END), 2) AS "5월",
        ROUND(SUM(CASE WHEN m.cohort_month = '2025-06-01' THEN m.avg_ltv END), 2) AS "6월",
        ROUND(w.weighted_avg_ltv, 2) AS "평균"
    FROM monthly_cohort_metrics m
    JOIN segment_weighted_avg w ON m.customer_type = w.customer_type
    GROUP BY m.customer_type, w.weighted_avg_ltv
)
SELECT * 
FROM pivot_data
ORDER BY CASE WHEN "세그먼트" = 'Loyal' THEN 1 WHEN "세그먼트" = 'Returning' THEN 2 ELSE 3 END
;




-- 4. 신규 고객 CAC
-- 매월 신규 유입 수가 10명미만으로 수치의 왜곡 발생을 방지하가 위해 월별 집계가 아닌 
-- 2025년 연간 CAC를 대표값으로 산출한다.
-- 정의: 신규 고객 1명을 데려오는 데 소요된 마케팅 비용
-- 공식: 2025년 연간 신규 총 광고비 / 2025년 연간 총 신규 고객 수

select
	count(distinct customer_id) as customer_count,
	sum(ad_spend) as total_spend,
    round(sum(ad_spend) / count(distinct customer_id), 2) as yearly_new_customer_cac
from sales_analytics
where order_date between "2025-01-01" and "2025-12-31"
	and customer_type = "New"
    and ad_spend > 0
;
    
