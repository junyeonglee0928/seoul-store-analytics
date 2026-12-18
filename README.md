
# 서울 상권 데이터 분석 프로젝트

## 프로젝트 개요

본 프로젝트는 **코드잇 스프린트 데이터 분석가 과정에서 수행한 데이터 분석 파이프라인 구축 미션**입니다.

서울 열린데이터광장에서 제공하는 상권 관련 데이터를 Open API로 수집하고, Google BigQuery에 적재한 후 SQL을 활용해 분석 데이터를 가공했습니다. 이후 dbt를 활용하여 분석 목적에 맞는 데이터 마트를 구축하고, Google Looker Studio(Data Studio)를 통해 분석 결과를 시각화했습니다.

데이터 수집부터 모델링, 데이터 품질 검증, 대시보드 제작까지 데이터 분석의 전체 과정을 경험하는 것을 목표로 했습니다.

## 프로젝트 수행 과정

### 1. 데이터 수집 및 적재

- 서울 열린데이터광장 Open API를 활용한 상권 관련 데이터 수집
- Python을 활용한 API 호출 및 데이터 전처리
- 수집 데이터 CSV 파일 저장
- Google BigQuery에 원천 데이터 적재

### 2. SQL 기반 데이터 가공

- BigQuery에서 SQL을 활용한 데이터 조회 및 분석
- 분석 목적에 따른 데이터 집계 및 테이블 결합
- 상권별 유동인구, 추정매출, 점포 데이터 가공

### 3. dbt 데이터 모델링

- dbt를 활용한 데이터 모델 구축
- 분석 목적에 따른 3개 Mart 모델 생성
- YAML 기반 데이터 품질 테스트 작성 및 검증
- 총 27개 데이터 테스트 통과

### 4. 대시보드 시각화

- Google Looker Studio를 활용한 분석 대시보드 제작
- 분석 주제별 데이터 시각화 및 주요 지표 구성
- 데이터 분석 결과를 활용한 상권 의사결정 가이드 제시

## 분석 주제

### Q1. 유동인구 대비 매출이 낮은 상권 탐색

상권별 유동인구와 추정매출을 비교하여 유동인구 규모에 비해 매출 수준이 낮은 상권을 탐색합니다.

### Q2. 업종별 경쟁 수준과 진입 기회 분석

상권별 업종 점포 수와 매출 데이터를 활용하여 업종별 경쟁 수준을 비교하고, 상대적으로 진입 기회를 검토할 수 있는 상권을 탐색합니다.

### Q3. 시간대별 유동인구와 매출 패턴 분석

시간대별 유동인구와 추정매출을 비교하여 상권의 시간대별 특성을 파악하고, 운영 전략 수립에 활용할 수 있는 정보를 도출합니다.

## 기술 스택

| 구분 | 활용 기술 |
|---|---|
| 데이터 수집 및 처리 | Python, Pandas |
| 데이터 저장 및 조회 | Google BigQuery, SQL |
| 데이터 모델링 | dbt, dbt_utils |
| 데이터 품질 검증 | dbt YAML Tests |
| 데이터 시각화 | Google Looker Studio |
| 버전 관리 | Git, GitHub |

## 데이터 구성

- 상권 영역 데이터 (Area)
- 상권 유동인구 데이터 (Population)
- 상권 추정매출 데이터 (Estimated Sales)
- 상권 점포 데이터 (Store)

## 프로젝트 구조

```text
seoul_store_analytics/
├── analyses/
├── macros/
├── models/
│   └── marts/
│       ├── mart_area_traffic_sales.sql
│       ├── mart_area_industry_saturation.sql
│       └── mart_area_time_analysis.sql
├── notebooks/
├── seeds/
├── snapshots/
├── tests/
├── dbt_project.yml
├── packages.yml
├── package-lock.yml
├── .gitignore
└── README.md
```

## 프로젝트 산출물

- **Python Notebook**: 서울 열린데이터광장 API 데이터 수집 코드
- **BigQuery**: 원천 데이터 적재 및 SQL 기반 데이터 가공
- **dbt**: 분석 목적별 Mart 모델 및 데이터 품질 테스트
- **Looker Studio**: 서울 상권 분석 대시보드
- **Dashboard PDF**: 대시보드 전체 화면 및 분석 결과
- **Dashboard URL**: Looker Studio 대시보드 공유 링크
