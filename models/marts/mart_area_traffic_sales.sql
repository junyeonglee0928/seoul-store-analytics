{{ config(materialized='table') }}

WITH sales_by_area AS (
  SELECT
    TRDAR_CD AS area_code,
    SUM(THSMON_SELNG_AMT) AS total_sales_amount,
    SUM(THSMON_SELNG_CO) AS total_sales_count
  FROM `da17-leejunyeong-gcp.codeit_sprint_mission_17.est_sales`
  GROUP BY TRDAR_CD
),

area_data AS (
  SELECT
    p.TRDAR_CD AS area_code,
    p.TRDAR_CD_NM AS area_name,
    a.TRDAR_SE_CD_NM AS area_type,
    a.SIGNGU_CD_NM AS district_name,
    a.ADSTRD_CD_NM AS neighborhood_name,
    a.RELM_AR AS area_size,
    p.TOT_FLPOP_CO AS total_floating_population,
    s.total_sales_amount,
    s.total_sales_count,
    SAFE_DIVIDE(s.total_sales_amount, s.total_sales_count) AS average_transaction_amount,
    SAFE_DIVIDE(s.total_sales_amount, p.TOT_FLPOP_CO) AS sales_per_floating_population
  FROM `da17-leejunyeong-gcp.codeit_sprint_mission_17.population` AS p
    INNER JOIN sales_by_area AS s
      ON p.TRDAR_CD = s.area_code
    LEFT JOIN `da17-leejunyeong-gcp.codeit_sprint_mission_17.area` AS a
      ON p.TRDAR_CD = a.TRDAR_CD
),

thresholds AS (
  SELECT
    APPROX_QUANTILES(total_floating_population, 2)[OFFSET(1)] AS median_population,
    APPROX_QUANTILES(total_sales_amount, 2)[OFFSET(1)] AS median_sales
  FROM area_data
  WHERE (total_floating_population IS NOT NULL)
    AND (total_sales_amount IS NOT NULL)
)

SELECT
  d.*,
  t.median_population,
  t.median_sales,
  CASE
    WHEN (d.total_floating_population >= t.median_population)
      AND (d.total_sales_amount < t.median_sales)
    THEN '기회 상권'
    WHEN (d.total_floating_population >= t.median_population)
      AND (d.total_sales_amount >= t.median_sales)
    THEN '우수 상권'
    WHEN (d.total_floating_population < t.median_population)
      AND (d.total_sales_amount >= t.median_sales)
    THEN '비효율 상권'
    ELSE '저활성 상권'
  END AS area_category
FROM area_data AS d
  CROSS JOIN thresholds AS t
ORDER BY d.total_floating_population DESC