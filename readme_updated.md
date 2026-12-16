# Data Analytics Portfolio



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



### 1. Business Demand Forecasting: Urban Bike-Sharing
Predicting the number of rented bikes using historical bike usage and weather data is the goal of this project. Data analysis in almost all aspects is carried out from explanatory data analysis to preprocessing data to feature engineering to deploying a model to performance evaluation. Also, a wide variety of visualisation is presented during the project.
- Programme language: Python
- Libraries: Numpy, Pandas, Matplotlib, Seaborn, Scipy, SKlearn, XGBoost, LightGBM
- M/L models: RandomForestClassifier, LinearRegression, Ridge, Lasso, RandomForestRegressor, GradientBoostingRegressor, XGBRegressor, LGBMRegressor – Compare performances of all and choose the best one.

👉 <a href="https://github.com/Cheon-Young-Hwa/data-analyst-portfolio/blob/main/1.bike_sharing_demand_prediction/biking_sharing_demand_ENG.ipynb
">Click here to view Project 1</a>


 

### 2. Product Experimentation & User Retention Analysis
Run A/B testing to determine wheather to move a gate in the mobile game that forces users to purchase an in-app itema or wait for some time. Define control and test groups and set up null and alternative hypothesis. To select the right t-test, normality and homogeneity are tested. An interpretation of the test and its implication are also added at the end of the prjoect.
- Programme language: Python
- Libraries: Numpy, Pandas, Matplotlib, Seaborn, Scipy
- Test methods: shapiro, leven, t-test, welch test, mannwhitneyu 

👉 <a href="https://github.com/Cheon-Young-Hwa/data-analyst-portfolio/blob/main/2.A%3AB_testing_mobile_game/ab_tesing_mobile_game_ENG.ipynb">Click here to view Project 2</a> 




### 3. Customer Lifecycle & Segmentation Analysis
Having an online mall's purchase data, we'll be doing RFM, Cohort, Segmentation, and Customer Lifetime Value Analysis.
- Programme language: Python
- Libraries: Numpy, Pandas, Matplotlib, Seaborn, lifetimes
- Test methods: BetaGeoFitter

👉 <a href="https://github.com/Cheon-Young-Hwa/data-analyst-portfolio/blob/main/3.crm_analytics_ENG.ipynb">Click here to view Project 3</a> 


