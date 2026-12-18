{{ config(materialized='table') }}

WITH sales_by_area_industry AS (
  SELECT
    TRDAR_CD AS area_code,
    SVC_INDUTY_CD AS industry_code,
    ANY_VALUE(SVC_INDUTY_CD_NM) AS industry_name,
    SUM(THSMON_SELNG_AMT) AS total_sales_amount,
    SUM(THSMON_SELNG_CO) AS total_sales_count
  FROM `da17-leejunyeong-gcp.codeit_sprint_mission_17.est_sales`
  GROUP BY TRDAR_CD, SVC_INDUTY_CD
),

area_industry_data AS (
  SELECT
    st.TRDAR_CD AS area_code,
    st.TRDAR_CD_NM AS area_name,
    a.TRDAR_SE_CD_NM AS area_type,
    a.SIGNGU_CD_NM AS district_name,
    a.ADSTRD_CD_NM AS neighborhood_name,
    a.RELM_AR AS area_size,
    st.SVC_INDUTY_CD AS industry_code,
    st.SVC_INDUTY_CD_NM AS industry_name,
    st.STOR_CO AS store_count,
    st.FRC_STOR_CO AS franchise_store_count,
    st.OPBIZ_STOR_CO AS opening_store_count,
    st.CLSBIZ_STOR_CO AS closing_store_count,
    st.OPBIZ_RT AS opening_rate,
    st.CLSBIZ_RT AS closing_rate,
    s.total_sales_amount,
    s.total_sales_count,
    SAFE_DIVIDE(s.total_sales_amount, s.total_sales_count) AS average_transaction_amount,
    SAFE_DIVIDE(s.total_sales_amount, st.STOR_CO) AS sales_per_store
  FROM `da17-leejunyeong-gcp.codeit_sprint_mission_17.store` AS st
    INNER JOIN sales_by_area_industry AS s
      ON st.TRDAR_CD = s.area_code
      AND st.SVC_INDUTY_CD = s.industry_code
    LEFT JOIN `da17-leejunyeong-gcp.codeit_sprint_mission_17.area` AS a
      ON st.TRDAR_CD = a.TRDAR_CD
  WHERE (s.total_sales_amount IS NOT NULL)
    AND (s.total_sales_count IS NOT NULL)
),

industry_thresholds AS (
  SELECT
    industry_code,
    APPROX_QUANTILES(store_count, 2)[OFFSET(1)] AS median_store_count,
    APPROX_QUANTILES(sales_per_store, 2)[OFFSET(1)] AS median_sales_per_store
  FROM area_industry_data
  WHERE (store_count IS NOT NULL)
    AND (sales_per_store IS NOT NULL)
  GROUP BY industry_code
)

SELECT
  d.*,
  t.median_store_count,
  t.median_sales_per_store,
  CASE
    WHEN (d.store_count >= t.median_store_count)
      AND (d.sales_per_store < t.median_sales_per_store)
    THEN '포화 상권'
    WHEN (d.store_count < t.median_store_count)
      AND (d.sales_per_store >= t.median_sales_per_store)
    THEN '진입 기회 상권'
    WHEN (d.store_count >= t.median_store_count)
      AND (d.sales_per_store >= t.median_sales_per_store)
    THEN '경쟁력 있는 상권'
    ELSE '저활성 상권'
  END AS saturation_category
FROM area_industry_data AS d
  INNER JOIN industry_thresholds AS t
    ON d.industry_code = t.industry_code
ORDER BY d.industry_name, d.store_count DESC