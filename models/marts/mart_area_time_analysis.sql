{{ config(materialized='table') }}

WITH sales_by_area AS (
  SELECT
    TRDAR_CD AS area_code,
    SUM(TMZON_00_06_SELNG_AMT) AS sales_00_06,
    SUM(TMZON_06_11_SELNG_AMT) AS sales_06_11,
    SUM(TMZON_11_14_SELNG_AMT) AS sales_11_14,
    SUM(TMZON_14_17_SELNG_AMT) AS sales_14_17,
    SUM(TMZON_17_21_SELNG_AMT) AS sales_17_21,
    SUM(TMZON_21_24_SELNG_AMT) AS sales_21_24
  FROM `da17-leejunyeong-gcp.codeit_sprint_mission_17.est_sales`
  GROUP BY TRDAR_CD
),

area_time_data AS (
  SELECT
    p.TRDAR_CD AS area_code,
    p.TRDAR_CD_NM AS area_name,
    a.TRDAR_SE_CD_NM AS area_type,
    a.SIGNGU_CD_NM AS district_name,
    a.ADSTRD_CD_NM AS neighborhood_name,
    p.TMZON_00_06_FLPOP_CO AS population_00_06,
    p.TMZON_06_11_FLPOP_CO AS population_06_11,
    p.TMZON_11_14_FLPOP_CO AS population_11_14,
    p.TMZON_14_17_FLPOP_CO AS population_14_17,
    p.TMZON_17_21_FLPOP_CO AS population_17_21,
    p.TMZON_21_24_FLPOP_CO AS population_21_24,
    s.sales_00_06,
    s.sales_06_11,
    s.sales_11_14,
    s.sales_14_17,
    s.sales_17_21,
    s.sales_21_24
  FROM `da17-leejunyeong-gcp.codeit_sprint_mission_17.population` AS p
    INNER JOIN sales_by_area AS s
      ON p.TRDAR_CD = s.area_code
    LEFT JOIN `da17-leejunyeong-gcp.codeit_sprint_mission_17.area` AS a
      ON p.TRDAR_CD = a.TRDAR_CD
),

area_time_unpivot AS (
  SELECT
    area_code,
    area_name,
    area_type,
    district_name,
    neighborhood_name,
    time_slot,
    floating_population,
    sales_amount
  FROM area_time_data
    CROSS JOIN UNNEST([
      STRUCT('00~06시' AS time_slot, population_00_06 AS floating_population, sales_00_06 AS sales_amount),
      STRUCT('06~11시' AS time_slot, population_06_11 AS floating_population, sales_06_11 AS sales_amount),
      STRUCT('11~14시' AS time_slot, population_11_14 AS floating_population, sales_11_14 AS sales_amount),
      STRUCT('14~17시' AS time_slot, population_14_17 AS floating_population, sales_14_17 AS sales_amount),
      STRUCT('17~21시' AS time_slot, population_17_21 AS floating_population, sales_17_21 AS sales_amount),
      STRUCT('21~24시' AS time_slot, population_21_24 AS floating_population, sales_21_24 AS sales_amount)
  ])
),

area_time_metrics AS (
  SELECT
    *,
    SUM(floating_population) OVER (PARTITION BY area_code) AS total_floating_population,
    SUM(sales_amount) OVER (PARTITION BY area_code) AS total_sales_amount
  FROM area_time_unpivot
)

SELECT
  area_code,
  area_name,
  area_type,
  district_name,
  neighborhood_name,
  time_slot,
  CASE time_slot
    WHEN '00~06시' THEN 1
    WHEN '06~11시' THEN 2
    WHEN '11~14시' THEN 3
    WHEN '14~17시' THEN 4
    WHEN '17~21시' THEN 5
    WHEN '21~24시' THEN 6
  END AS time_slot_order,
  floating_population,
  sales_amount,
  SAFE_DIVIDE(floating_population, total_floating_population) AS floating_population_ratio,
  SAFE_DIVIDE(sales_amount, total_sales_amount) AS sales_ratio,
  SAFE_DIVIDE(sales_amount, total_sales_amount) - SAFE_DIVIDE(floating_population, total_floating_population) AS sales_population_gap,
  CASE
    WHEN SAFE_DIVIDE(sales_amount, total_sales_amount) - SAFE_DIVIDE(floating_population, total_floating_population) > 0
    THEN SAFE_DIVIDE(sales_amount, total_sales_amount) - SAFE_DIVIDE(floating_population, total_floating_population)
    ELSE NULL
  END AS positive_gap,
  CASE
    WHEN SAFE_DIVIDE(sales_amount, total_sales_amount) - SAFE_DIVIDE(floating_population, total_floating_population) < 0
    THEN SAFE_DIVIDE(sales_amount, total_sales_amount) - SAFE_DIVIDE(floating_population, total_floating_population)
    ELSE NULL
  END AS negative_gap
FROM area_time_metrics
WHERE (total_floating_population > 0)
  AND (total_sales_amount > 0)
ORDER BY area_name, time_slot_order