# Data Analytics Portfolio


## 1. Project Introduction

### Portfolio Purpose & Overview
This portfolio showcases end-to-end data analytics projects spanning customer retention, CRM segmentation, marketing ROI, product profitability, demand forecasting, and product experimentation. Each project translates raw behavioral, transactional, and experimental data into clear business questions, actionable recommendations, and measurable decision support.

### Analytics Domains & Approach
- **Customer & CRM Analytics:** Cohort retention, churn analysis, RFM segmentation, repurchase timing, and probabilistic CLV modeling (BG/NBD).
- **Marketing & Financial Analytics:** Segment-level ROAS, customer acquisition/retention costs (CAC/CRC), LTV comparison, and category profit margin/cost-driver diagnostics.
- **Predictive & Product Analytics:** Feature engineering, tree-based regression forecasting (RMSLE), and statistical A/B hypothesis testing (Shapiro-Wilk, Mann-Whitney U).

### Core Competencies
- **Data Wrangling & Querying:** SQL (MySQL) and Python (`pandas`, `numpy`) for data cleaning, cohort definition, outlier handling, and metric aggregation.
- **Statistical & Predictive Modeling:** Cohort/RFM frameworks, hypothesis testing, lifetime value modeling, and gradient boosted forecasting (`LightGBM`, `XGBoost`).
- **Business Storytelling & Actionability:** Connecting quantitative findings and visualizations to practical retention, budget allocation, pricing, and product strategies.


---

## 2. Project Overview


## Project 01. Repeat Purchase Analysis
**Domain:** Customer Analytics | E-commerce Analytics

### Project Description
Analyzes 6-month repeat purchase behavior using the Olist dataset to evaluate repurchase timing, compare one-time vs. repeat customers, and examine whether delivery or review scores relate to retention.

### Business Questions
- What is the 6-month repeat purchase rate and time to second purchase?
- How do purchasing behaviors (RFM, AOV) differ between one-time and repeat customers?
- Are delivery delays or review scores linked to repeat purchases, and what actions can lift retention?

### Analytical Approach
1. **Cohort & Metrics:** Defined Sep 2017–Feb 2018 delivered cohorts (6-month window) and measured repeat rate, orders/customer, and time to 2nd purchase.
2. **Behavior & Experience:** Compared RFM, AOV, delivery delay rates, and review scores between one-time and repeat buyers to inform retention actions.

### Key Metrics
- Repeat Purchase Rate, Orders per Customer, Days to Second Purchase
- Recency, Frequency, Monetary Value, Average Order Value (AOV)
- Delivery Delay Rate, Average Review Score

### Tools & Methods
- **SQL (MySQL):** Extraction, joins, KPI aggregation
- **Methods:** Cohort Analysis, RFM Analysis, Descriptive Analytics

### Key Findings & Implications
Within 6 months, repeat purchase rate was **3.05%** (1,045/34,215), with repeat buyers averaging **2.1 orders** and **USD 256.78** spend vs. **1.0** and **USD 135.39** for one-time buyers; median repurchase time was **15 days** (mean **42.2**), while delivery delays (**9.2%** vs. **9.9%**) and review scores (**4.11** vs. **4.07**) were similar, indicating re-engagement timing and marketplace fragmentation matter more than initial delivery/satisfaction and warrant targeted post-purchase campaigns, category cycle timing, coupons/cross-sell, and loyalty tests.

👉 <a href="repeat_purchase_analysis/repeat_purchase_analysis_report.pdf">Click here to view Project 1</a>

---

## Project 02. Customer Retention & Churn Analysis
**Domain:** Customer Analytics | Retention & CRM Strategy

### Project Description
Analyzes customer retention, churn, and RFM segments using an e-commerce dataset to identify churn patterns, evaluate repurchase cycles, and prioritize high-value customer retention strategies.

### Business Questions
- Which customers are churning, and what are the monthly cohort retention and 90-day churn rates?
- How long does it take customers to make a repeat purchase, and how are purchasing behaviors (RFM) distributed?
- Which customer segments should be prioritized first, and what retention actions are most effective?

### Analytical Approach
1. **Retention & Churn Tracking:** Analyzed 2024 monthly cohorts (M1–M12), 6-month repeat rates, time to 2nd order, and 90-day churn rates (as of Dec 31, 2025).
2. **RFM Segmentation & Prioritization:** Scored 2025 Recency, Frequency, and 12-month CMV to classify 5 customer segments and define targeted retention actions.

### Key Metrics
- Cohort Retention Rate (M1–M12), 90-Day Churn Rate
- 6-Month Repeat Purchase Rate, Days to Second Purchase
- Purchase Frequency, Recency (Days Since Last Purchase), 12-Month Customer Monetary Value (CMV)

### Tools & Methods
- **Methods:** Cohort Analysis, Churn Analysis, RFM Segmentation, Descriptive Analytics
- **Visualization:** Heatmaps, Box Plots

### Key Findings & Implications
While 6-month repeat purchase rate reached **29.56%**, 90-day churn hit **75.02%** with a median repurchase cycle of **165.0 days** (mean **197.3 days**) and median CMV of **1,460.98** (top 20% at **3,047.03**), reflecting long replacement cycles for high-ticket electronics/jewelry and indicating a need to prioritize **At-Risk High-Value** win-back campaigns, VIP care for **Core** buyers, and accessory cross-selling rather than short-term promos.

👉 <a href="customer_retention_analysis/customer_retention_analysis_report.pdf">Click here to view Project 2</a>

---

## Project 03. Customer Lifecycle & Segmentation Analysis
**Domain:** Customer Analytics | Customer Segmentation & CLV Modeling

### Project Description
Analyzes UK-centered European online retail transaction data (541K+ records) using RFM segmentation, monthly cohort analysis, and probabilistic BG/NBD modeling to evaluate customer retention and forecast future purchase frequency.

### Business Questions
- How are customers distributed across RFM segments, and which groups drive the majority of revenue?
- How does monthly cohort retention evolve over a 12-month lifecycle?
- Which repeat customers are predicted to generate the highest future transaction volume?

### Analytical Approach
1. **Preprocessing & RFM Segmentation:** Cleaned missing IDs, cancellations (`C` prefix), and IQR outliers, then scored 4,339 customers into 10 RFM segments to compare customer share vs. revenue contribution.
2. **Cohort & CLV Modeling:** Tracked 2010–2011 monthly cohort retention rates and trained a BG/NBD model (`lifetimes`) on 2,845 repeat buyers to forecast 1-week and 1-month purchase expectations.

### Key Metrics
- Recency, Frequency, Monetary Value (RFM Scores & Segments)
- Monthly Cohort Retention Rate (M0–M12)
- Tenure (`T`), Average Order Value (AOV), Expected Future Purchases (BG/NBD)

### Tools & Methods
- **Python:** `pandas`, `numpy`, `lifetimes` (BG/NBD), `matplotlib`, `seaborn`
- **Methods:** IQR Outlier Handling, RFM Segmentation, Cohort Analysis, Probabilistic CLV Modeling

### Key Findings & Implications
Core active segments (**Champions**, **Loyal Customers**, **Potential Loyalists**) comprised **44.3%** of customers yet generated **81.6%** of total revenue (**Champions** alone drove **50.3%** from **14.8%** of users), whereas at-risk/dormant segments accounted for **46.3%** of users but only **13.8%** of revenue; combined with 15%–37% M1 cohort retention and BG/NBD transaction forecasts, resources should prioritize VIP retention for Champions, loyalty upgrades for Potential Loyalists, and targeted win-back campaigns for At-Risk buyers.

👉 <a href="Customer Lifecycle & Segmentation Analysis.ipynb">Click here to view Project 3</a>

---

## Project 04. Marketing Performance Analysis
**Domain:** Marketing Analytics | Retention ROI & Budget Allocation

### Project Description
Evaluates 2025 e-commerce marketing spend efficiency across customer segments (Loyal, Returning, New) using CRC, ROAS, LTV, and CAC to optimize retention-focused budget allocation.

### Business Questions
- Which segment delivers higher marketing efficiency between Loyal (89.9% of budget) and Returning customers?
- Is underinvestment in new customer acquisition limiting overall customer pool growth?

### Analytical Approach
1. **Retention Efficiency & LTV:** Filtered paid channels (`ad_spend > 0`) for 2025 completed orders, applied category-weighted CPO cost simulation, and compared monthly CRC, ROAS, and 6-month post-repurchase LTV across Loyal vs. Returning segments.
2. **Acquisition & Budget Audit:** Calculated annual new customer CAC (78 new buyers) and evaluated spend share across Loyal (89.9%), Returning (9.5%), and New (0.6%) segments to identify allocation imbalances.

### Key Metrics
- Customer Retention Cost (CRC), Segment ROAS (Loyal vs. Returning)
- 6-Month Post-Repurchase LTV, Annual Customer Acquisition Cost (CAC)
- Marketing Spend Share (%)

### Tools & Methods
- **Methods:** Marketing ROI & ROAS Analysis, Cohort LTV Analysis, CPO Cost Simulation, Descriptive Analytics
- **Visualization:** Monthly Trend Line Charts

### Key Findings & Implications
**Loyal** customers outperformed **Returning** customers with lower CRC (**USD 30–34** vs. **46–61**), 1.5x higher ROAS (**33–34** vs. **18–22**), and 32% higher 6-month LTV (**USD 1,805** vs. **1,366**), while annual new CAC stood at **USD 62.35**; however, allocating **89.9%** of budget to Loyal buyers restricted pool expansion, indicating a need to reallocate spend toward **Returning** retargeting/lock-in triggers and **New** acquisition campaigns while shifting retention toward low-cost on-site automation.


👉 <a href="marketing_performance_analysis/marketing_performane_analysis_report.pdf">Click here to view Project 4</a>



---

## Project 05. Product Profitability Analysis
**Domain:** Business & Financial Analytics

### Project Description
Evaluates 2025 e-commerce product category profitability by analyzing net sales, return-adjusted profit, profit margins, discount rates, and cost ratios to distinguish high-revenue items from truly profitable products.

### Business Questions
- Which product categories drive top-line net sales and sales volume?
- Do high-revenue categories consistently generate proportionate bottom-line profit?
- Are low-margin categories driven by excessive discounting or underlying cost structures?

### Analytical Approach
1. **Profitability Ranking:** Aggregated 2025 completed orders and adjusted return losses (`-product_cost` for defective/damaged returns) to rank subcategories by Net Sales, Total Profit, and Profit Margin against industry benchmarks.
2. **Margin Driver Diagnosis:** Analyzed Discount Rate, Return Rate, and Cost of Sales (%) across 3 portfolio quadrants (High Sales/High Profit, High Sales/Low Margin, Low Sales/High Margin) to formulate category strategies.

### Key Metrics
- Net Sales, Total Profit, Profit Margin (%)
- Discount Rate (%), Estimated Product Return Rate (%), Cost of Sales (%), Quantity Sold

### Tools & Methods
- **Methods:** Product Portfolio Matrix Analysis, Margin & Cost Structure Analysis, Benchmark Comparison
- **Visualization:** Horizontal Bar Charts

### Key Findings & Implications
High-ticket IT/electronics led performance—**Smartphones** ranked #1 in both Net Sales (**USD 1.26M**) and Total Profit (**USD 492K**, **38.91%** margin), followed by **TVs** and **Smart Watches**—while **Bracelets** showed strong sales (**USD 772K**) but below-average margin (**37.76%** vs. **46.74%** avg) due to a **65.18%** cost ratio rather than discounting (**19.22%**), and **Watches** emerged as a high-margin hidden gem (**49.15%** margin, **5.57%** return rate), warranting vendor cost renegotiation for jewelry, accessory bundling for core electronics, and scaling visibility/cross-selling for Watches.


👉 <a href="product_profitability_analysis/product_profitabiliyt_analysis.pdf">Click here to view Project 5</a>

---


## Project 06. Business Demand Forecasting: Urban Bike-Sharing
**Domain:** Demand Forecasting | Predictive Analytics & Machine Learning

### Project Description
Predicts hourly urban bike-sharing rental demand in Washington D.C. (Capital Bikeshare) by combining historical rental logs with temporal and meteorological features to minimize RMSLE.

### Business Questions
- How do temporal cycles (hour, working day, season) and weather conditions affect hourly bike rental demand?
- How do data preprocessing steps (outlier handling, zero-windspeed imputation, log transformation) impact model accuracy?
- Which regression algorithm achieves the lowest Root Mean Squared Logarithmic Error (RMSLE)?

### Analytical Approach
1. **EDA & Feature Engineering:** Extracted datetime components, removed multicollinear `atemp` (`r = 0.98`), filtered IQR outliers, imputed zero `windspeed` values via `RandomForestClassifier`, applied `log1p` transformation to target `count`, and one-hot encoded categorical variables.
2. **Model Benchmarking:** Trained and compared linear models (`LinearRegression`, `Ridge`, `Lasso`) against tree-based ensembles (`RandomForest`, `GBM`, `XGBoost`, `LightGBM`) on a 70/30 train-validation split using RMSLE.

### Key Metrics
- Root Mean Squared Logarithmic Error (RMSLE)
- Hourly Rental Demand (`count`), Feature Correlation & Regression Coefficients

### Tools & Methods
- **Python:** `pandas`, `numpy`, `scikit-learn`, `xgboost`, `lightgbm`, `matplotlib`, `seaborn`
- **Methods:** Exploratory Data Analysis, Random Forest Imputation, Log Transformation, Tree-Based Ensemble Regression

### Key Findings & Implications
Rental demand peaked sharply during working-day commute rush hours (8 AM and 5–6 PM) and warmer months, while tree-based models substantially outperformed linear baselines after one-hot encoding (**LightGBM** achieved the lowest validation RMSLE of **0.301** vs. **0.325** for XGBoost, **0.340** for GBM, **0.343** for Random Forest, and **0.595** for Linear Regression), providing an accurate forecasting pipeline for fleet rebalancing and station capacity planning.


👉 <a href="1.bike_sharing_demand_prediction/biking_sharing_demand_ENG.ipynb">Click here to view Project 6</a>


---

## Project 07. Product Experimentation & User Retention Analysis
**Domain:** Product Analytics

### Project Description
Analyzes A/B test data from 90,189 Cookie Cats mobile game players to evaluate whether moving the first gate from level 30 to level 40 impacts game rounds played and 1-day/7-day user retention.

### Business Questions
- Does moving the first gate from level 30 to level 40 significantly change the number of game rounds played in the first week?
- How do 1-day and 7-day retention rates compare between `gate_30` (Control) and `gate_40` (Test)?
- What early player behaviors indicate opportunities to improve retention?

### Analytical Approach
1. **Data Audit & Outlier Removal:** Verified zero missing values across 90,189 users, removed the extreme `sum_gamerounds` outlier (`49,854`), and examined early round drop-off patterns.
2. **Non-Parametric A/B Testing:** Tested normality with Shapiro-Wilk and compared `gate_30` vs. `gate_40` game rounds using the Mann-Whitney U test alongside 1-day and 7-day retention comparisons.

### Key Metrics
- First-Week Game Rounds Played (`sum_gamerounds`)
- 1-Day Retention (`retention_1`), 7-Day Retention (`retention_7`), Consecutive Retention

### Tools & Methods
- **Python:** `pandas`, `numpy`, `scipy.stats`, `matplotlib`, `seaborn`
- **Methods:** A/B Hypothesis Testing, Shapiro-Wilk Normality Test, Mann-Whitney U Test, Retention Analysis

### Key Findings & Implications
Shapiro-Wilk rejected normality and the Mann-Whitney U test showed no statistically significant difference in game rounds between `gate_30` and `gate_40` (**p = 0.0509**, medians **17.0** vs. **16.0**), while 1-day (**44.82%** vs. **44.23%**) and 7-day (**19.02%** vs. **18.20%**) retention were also closely aligned and 3,994 users never played a round after install; keep the current gate setup unless further data proves otherwise, and focus on post-install onboarding, UX clarity, and early-stage engagement.


👉 <a href="product_experimentation_user_retention_analysis/Product_Experimentation_User_Retention_Analysis.ipynb">Click here to view Project 7</a>




---

## K-pop Comeback Performance & Promotion Strategy Analysis

**Domain:** Entertainment Analytics | Marketing Analytics | Business Strategy

### Project Description

Analyzes the comeback performance of RIIZE and NCT WISH, two K-pop boy groups under SM Entertainment, using publicly available data. Establishes a multidimensional KPI framework, evaluates comeback performance, explores potential drivers of performance differences, and develops actionable promotion and fandom growth strategies.

### Business Questions

- How can comeback performance be systematically measured across different dimensions of fan engagement and consumption?
- How do comeback performance patterns differ between RIIZE and NCT WISH?
- What factors may explain differences in content consumption, music consumption, and audience growth?
- How can promotion strategies be improved to drive sustained engagement and expand the listener base?

### Analytical Approach

1. **KPI Framework Design:** Established a performance measurement framework covering public interest, content consumption, music consumption, audience growth, and album sales.
2. **Comeback Performance Analysis:** Compared historical comeback performance across artists, albums, and post-release periods to identify growth patterns and performance gaps.
3. **Hypothesis Development:** Investigated fandom characteristics, consumption patterns, and promotion strategies to explore potential drivers of performance differences.
4. **Business Insights & Action Items:** Developed artist-specific strategic recommendations, actionable promotion initiatives, and KPIs to evaluate their effectiveness.

### Key Metrics

- Public Interest (Google Trends)
- Monthly Music Video Views
- Circle Digital Index (Weeks 1, 4, 8, and 12)
- Spotify Korea Streams (First 7 Days)
- Spotify Global Monthly Listeners
- Hanteo First-Week Album Sales

### Tools & Methods

- **Data Sources:** Google Trends, YouTube, Circle Chart, Spotify, Hanteo Chart
- **Methods:** KPI Framework Design, Comparative Analysis, Trend Analysis, Hypothesis Development, Promotion Strategy Analysis

### Key Findings & Implications

**RIIZE** demonstrated growth in its global listener base, while recent comebacks showed weaker initial content and music consumption and reduced audience expansion. **NCT WISH** achieved growth in mini-album sales and recent music video consumption, but music consumption sustainability and listener growth varied across comebacks.

These findings highlight the importance of evaluating album sales, content consumption, music consumption, and audience growth independently rather than relying on a single success metric. **Artist-specific promotion strategies** should focus on sustained music consumption and listener expansion, supported by measurable KPIs and further hypothesis validation using internal audience and campaign data.

👉 <a href="[Comeback_Performance_Analysis_천영화.pdf](https://github.com/Cheon-Young-Hwa/data-analyst-portfolio/blob/main/Comeback_Performance_Analysis_천영화.pdf)">Click here to view Project 8</a>


