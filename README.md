# Call Center Operations Analytics

**An end-to-end operations analytics portfolio project using MySQL and Power BI.**

This project explores a **simulated** customer-support call center dataset to measure performance, compare service queues, and identify potential operational bottlenecks. It is a portfolio exercise, **not** an analysis of SnappPay's internal data.

## Dashboard


## Interactive Dashboard

The Power BI dashboard provides an overview of call center
performance, including operational KPIs, queue performance,
service levels, and hourly call volume.

![Call Center Operations Dashboard](dashboard/dashboard.png)

**Tools:** MySQL, Power BI, DAX, Power Query


## Dataset

- **Period:** February 2025
- **Incoming calls:** 800 (695 answered; 105 abandoned)
- **Support queues:** 5
- **Source:** [Call Centre Dataset – Calls, Agents, Queues and Abandonment](https://databasesample.com/datasets/call-centre-dataset-calls-agents-queues-and-abandonment)
- **Nature of data:** Simulated / sample data

The dataset includes call statuses, timestamps, queue assignments, wait and handling times, and agent-related fields.

## Tools and Skills

- **MySQL:** CSV ingestion, data validation, JOINs, grouping, conditional aggregation, hourly analysis
- **Power Query:** Data type transformations and preparation
- **Power BI / DAX:** Data modeling, KPI measures, interactive visualizations

## Core KPIs

| Metric | Result |
| --- | ---: |
| Total calls | 800 |
| Answered calls | 695 |
| Abandoned calls | 105 |
| Answer rate | 86.88% |
| Abandonment rate | 13.13% |
| Average handling time (answered calls) | 217.4 sec |

**Service level definition:** Percentage of *all incoming calls* answered within the corresponding queue's 30-second target; abandoned calls are included in the denominator. AHT is based on recorded `handle_seconds` for answered calls.

## Key Findings

1. **Service levels varied by queue.** Billing achieved the highest service level (83.57%), while Complaints had the lowest (40.70%).
2. **Complaints had the highest abandonment rate (16.28%)** and the longest average handling time (322.38 sec). These patterns warrant investigation rather than proving that handling time caused abandonment.
3. **Technical Support had the largest absolute number of calls outside SLA (105)**, despite having a lower abandonment rate than several other queues.
4. **The busiest hour was 14:00**, with 92 incoming calls. During busy daytime periods, 11:00 had the highest observed abandonment rate among the hours examined with at least 30 calls (17.86%).
5. **Abandoned calls had an average recorded time to abandonment of 51.79 sec**, compared with an average speed of answer of 24.81 sec for answered calls. These represent different groups and should not be interpreted as causal evidence.

## Analytical Workflow

1. Imported CSV data into MySQL and validated table counts and identifiers.
2. Investigated an initial incomplete import and recovered 105 abandoned-call records using a staging table and a controlled insert.
3. Calculated response, abandonment, service-level, handling-time, and hourly-volume metrics with SQL.
4. Loaded the `calls` and `queues` tables into Power BI and established a one-to-many relationship (`queues[id]` → `calls[queue_id]`).
5. Built DAX measures and visualizations for operational reporting.

## Recommendations

- Review the Complaints queue for case complexity, queue handling, and support processes.
- Investigate staffing coverage and workload in Technical Support, which contributed the most calls outside the SLA threshold.
- Monitor demand around peak hours and compare staffing levels with arrival volumes before proposing changes to shift allocation.
- Track service level, abandonment, and handling time together rather than relying on a single metric.

## Limitations

- The data is simulated and may not reflect the behavior of a real call center.
- Observed associations do not establish causality.
- Staffing rosters, actual agent availability, and more detailed call outcomes were not available to support definitive workforce recommendations.
- The KPI definitions above are project-specific; operational definitions can differ across organizations.

## Repository Structure

```text
call-center-operations-analytics/
├── README.md
├── dashboard/
│   ├── Call_Center_Operations_Analytics.pbix
│   └── dashboard.png
├── sql/
│   └── operations_analysis.sql
└── data/
    ├── calls.csv
    └── queues.csv
```

> The directory tree shows the intended repository layout. Add only files that you actually publish, and update this section accordingly.

## Author

**Mahdi Taheri**  
M.Sc. Student in Data Science — Allameh Tabataba'i University  
B.Sc. in Statistics — Ferdowsi University of Mashhad  
[GitHub profile](https://github.com/M-taheri-um-ac)
