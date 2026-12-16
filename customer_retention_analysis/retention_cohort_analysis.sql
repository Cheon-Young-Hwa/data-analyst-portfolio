-- 미니 컨설팅 프로젝트 --
-- #4. Customer Retention 분석 -- 
-- 마케팅 데이터 사용 -- 




-- 1. Retention Rate --

WITH customer_orders AS (
    -- 1. 주문 테이블과 고객 테이블을 조인하여 delivered 주문 및 customer_unique_id 추출
    SELECT 
        customer_id,
        order_id,
        order_date,
        DATE_FORMAT(order_date, '%Y-%m-01') AS order_month
    FROM sales
    WHERE order_status = 'Completed'
),
customer_cohort AS (
    -- 2. 각 고유 고객별 첫 구매일(Cohort 기준) 산출 및 HAVING 절을 활용한 코호트 기간 필터링
    SELECT 
        customer_id,
        MIN(order_date) AS first_order_date,
        DATE_FORMAT(MIN(order_date), '%Y-%m-01') AS cohort_month
    FROM customer_orders
    GROUP BY customer_id
    HAVING first_order_date BETWEEN '2024-01-01' AND '2024-12-31'
),
cohort_activity AS (
    -- 3. 코호트 고객들의 주문 내역과 코호트 월 간의 경과 월(Month Index, M0~M6) 계산
    SELECT 
        c.cohort_month,
        co.customer_id,
        TIMESTAMPDIFF(MONTH, c.cohort_month, co.order_month) AS m_index
    FROM customer_orders co
    JOIN customer_cohort c ON co.customer_id = c.customer_id
    WHERE co.order_date <= '2025-12-31'
      AND co.order_date >= c.first_order_date
      AND TIMESTAMPDIFF(MONTH, c.cohort_month, co.order_month) BETWEEN 0 AND 12
    GROUP BY c.cohort_month, co.customer_id, m_index
),
cohort_sizes AS (
    -- 4. 각 코호트별 초기 고객 수 (M0 기준) 산출
    SELECT 
        cohort_month,
        COUNT(DISTINCT customer_id) AS m0_size
    FROM customer_cohort
    GROUP BY cohort_month
),
monthly_retention_counts AS (
    -- 5. 코호트별, 경과 월(m_index)별 활성 고유 고객 수 산출
    SELECT 
        cohort_month,
        m_index,
        COUNT(DISTINCT customer_id) AS active_customers
    FROM cohort_activity
    GROUP BY cohort_month, m_index
),
retention_rate_calc AS (
    -- 6. 리텐션율(%) 산출 (해당 월 활성 고객 수 / M0 초기 고객 수 * 100)
    SELECT 
        r.cohort_month,
        r.m_index,
        ROUND((r.active_customers * 100.0) / cs.m0_size, 2) AS retention_rate
    FROM monthly_retention_counts r
    JOIN cohort_sizes cs ON r.cohort_month = cs.cohort_month
)
-- 7. M0 ~ M6 히트맵 형태 피벗(Pivot) 가공
SELECT 
    cohort_month AS "Cohort",
    ROUND(SUM(CASE WHEN m_index = 0 THEN retention_rate END), 2) AS "M0",
    ROUND(SUM(CASE WHEN m_index = 1 THEN retention_rate END), 2) AS "M1",
    ROUND(SUM(CASE WHEN m_index = 2 THEN retention_rate END), 2) AS "M2",
    ROUND(SUM(CASE WHEN m_index = 3 THEN retention_rate END), 2) AS "M3",
    ROUND(SUM(CASE WHEN m_index = 4 THEN retention_rate END), 2) AS "M4",
    ROUND(SUM(CASE WHEN m_index = 5 THEN retention_rate END), 2) AS "M5",
    ROUND(SUM(CASE WHEN m_index = 6 THEN retention_rate END), 2) AS "M6",
    ROUND(SUM(CASE WHEN m_index = 7 THEN retention_rate END), 2) AS "M7",
    ROUND(SUM(CASE WHEN m_index = 8 THEN retention_rate END), 2) AS "M8",
    ROUND(SUM(CASE WHEN m_index = 9 THEN retention_rate END), 2) AS "M9",
    ROUND(SUM(CASE WHEN m_index = 10 THEN retention_rate END), 2) AS "M10",
    ROUND(SUM(CASE WHEN m_index = 11 THEN retention_rate END), 2) AS "M11",
    ROUND(SUM(CASE WHEN m_index = 12 THEN retention_rate END), 2) AS "M12"    
FROM retention_rate_calc
GROUP BY cohort_month
ORDER BY cohort_month ASC
;


-- 2. Churn Rate --

WITH customer_orders AS (
    -- 1. 주문 테이블과 고객 테이블을 조인하여 기간 내 delivered 주문 및 customer_unique_id 추출
    SELECT 
        customer_id,
        order_date
    FROM sales
    WHERE order_status = 'Completed'
     AND order_date <= '2025-12-31'
),
customer_summary AS (
    -- 2. 각 고객별 첫 구매일과 마지막 구매일 산출
    SELECT 
        customer_id,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date
    FROM customer_orders
    GROUP BY customer_id
),
churn_base AS (
    -- 3. Churn 판정 대상 고객 및 이탈 여부 판정
    -- 분모(is_target): 분석 기준일(2025-12-31)까지 첫 구매 후 최소 90일/180일 이상 경과하여 관측이 가능한 고객
    -- 분자(is_churned): 대상 고객 중 마지막 구매일로부터 90일 이상 미구매한 고객
    SELECT 
        customer_id,
        CASE 
            WHEN DATEDIFF('2025-12-31', first_order_date) >= 90 THEN 1 
            ELSE 0 
        END AS is_target_90days,
        CASE 
            WHEN DATEDIFF('2025-12-31', first_order_date) >= 90 
             AND DATEDIFF('2025-12-31', last_order_date) >= 90 THEN 1 
            ELSE 0 
        END AS is_churned_90days,
        CASE 
            WHEN DATEDIFF('2025-12-31', first_order_date) >= 180 THEN 1 
            ELSE 0 
        END AS is_target_180days,
        CASE 
            WHEN DATEDIFF('2025-12-31', first_order_date) >= 180 
             AND DATEDIFF('2025-12-31', last_order_date) >= 180 THEN 1 
            ELSE 0 
        END AS is_churned_180days
    FROM customer_summary
)
-- 4. 최종 Churn Rate (%) 산출
SELECT 
    ROUND(
        (SUM(is_churned_90days) * 100.0) / NULLIF(SUM(is_target_90days), 0), 
        2
    ) AS "90 days chun rate (%)",
    ROUND(
        (SUM(is_churned_180days) * 100.0) / NULLIF(SUM(is_target_180days), 0), 
        2
    ) AS "180 days chun rate (%)"
FROM churn_base
WHERE is_target_90days = 1 or is_target_180days = 1 
;



-- 3. Repeat Purchase Rate (재구매율) --

WITH customer_orders AS (
    SELECT 
        customer_id,
        order_id,
        order_date
    FROM sales
    WHERE order_status = 'Completed'
      AND order_date BETWEEN '2024-01-01' AND '2024-12-31'
),
customer_first_purchase AS (
    -- 2. 각 고유 고객별 첫 구매일(가입일) 산출
    SELECT 
        customer_id,
        MIN(order_date) AS first_order_date
    FROM customer_orders
    GROUP BY customer_id
),
customer_repeat_summary AS (
    -- 3. 각 고객별로 '첫 구매 후 6개월 이내'에 발생한 총 주문 횟수 집계
    SELECT 
        cfp.customer_id,
        COUNT(DISTINCT co.order_id) AS total_orders_in_6m
    FROM customer_first_purchase cfp
    JOIN customer_orders co ON cfp.customer_id = co.customer_id
    WHERE co.order_date >= cfp.first_order_date
      AND co.order_date < DATE_ADD(cfp.first_order_date, INTERVAL 6 MONTH)
    GROUP BY cfp.customer_id
)
-- 4. 전체 분석 대상 고객 수(분모)와 6개월 내 2회 이상 구매한 고객 수(분자)를 이용한 최종 재구매율 산출
SELECT 
    COUNT(customer_id) AS total_customers,
    SUM(CASE WHEN total_orders_in_6m >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        (SUM(CASE WHEN total_orders_in_6m >= 2 THEN 1 ELSE 0 END) * 100.0) / NULLIF(COUNT(customer_id), 0), 
        2
    ) AS "Repeat purchase rate (%)"
FROM customer_repeat_summary;




