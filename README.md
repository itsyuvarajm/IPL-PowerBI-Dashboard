# 🏏 IPL Analytics Dashboard — Power BI

> Ball-by-ball analysis of the Indian Premier League (2008–2025) built on a custom SQL star schema and visualised in Power BI across three analytical layers: **Batting**, **Bowling**, and **Team Performance**.

---

## 📸 Dashboard Preview

### 🏠 Summary — Home Page
![Summary](images/summary.png)

### 🏏 Batting Analysis
![Batting Analysis](images/batting_analysis.png)

### 🎳 Bowling Analysis
![Bowling Analysis](images/bowling_analysis.png)

### 🏆 Team Performance
![Team Performance](images/team_performance.png)

---

## 📌 Project Overview

This end-to-end analytics project transforms raw IPL ball-by-ball CSV data into an interactive Power BI dashboard.  
The pipeline covers data modelling in SQL Server, star schema design, and multi-page visual storytelling in Power BI.

---

## 🗂️ Data Pipeline

```
Raw CSV  →  SQL Server (raw_csv staging)  →  Star Schema  →  Power BI
```

### Star Schema

| Table | Type | Description |
|---|---|---|
| `fact_deliveries` | Fact | One row per ball — runs, wickets, extras |
| `dim_match` | Dimension | Match-level info, toss, result, stage |
| `dim_date` | Dimension | Date, month, year, quarter, season |
| `dim_players` | Dimension | All batters and bowlers |
| `dim_team` | Dimension | Franchise names (normalised across seasons) |
| `dim_venue` | Dimension | Stadium and city |

---

## 📊 Dashboard Pages

### 1. Summary (Home)
- **KPI Cards** — Total Matches · Total Runs · Total Wickets · Sixes · Fours
- **Team Wins – All Time** bar chart
- **Wicket Types** donut chart (Caught 62.9% · Bowled 17% · LBW · Run Out · Others)
- **Chasing Team Win %** gauge — 54%
- Slicers for **Team Name** and **Season**

### 2. Batting Analysis
- Most Runs: **V Kohli — 8,157**
- Most Sixes: **CH Gayle — 377**
- Best Strike Rate: **V Suryavanshi — 216.51**
- Most Fours: **S Dhawan — 849**
- Runs by position group (Top Order · Middle · Lower)
- Run Rate by Overs (powerplay → death trend)
- Total Runs by Year (2005–2025)
- Top batters leaderboard

### 3. Bowling Analysis
- Most Wickets: **YS Chahal — 265**
- Total Wickets by Year trend
- Death Over wicket specialists
- Economy by Phase (Powerplay 7.8 · Middle 8.0 · Death 10.3)
- Dot Ball % by Phase (Powerplay 47% highest)
- **Economy vs Wickets** scatter — quadrant view of bowler effectiveness
- Full stats table: Wickets · Economy · Bowling Average

### 4. Team Performance
- Highest Team RR: **Gujarat Titans — 9.03**
- Batting & Bowling RR scatter by team
- Batting Run Rate trend by season (7.2 in 2009 → 8.6 in 2023)
- Teams Run Rate leaderboard
- Runs by Over Phase: Powerplay · Middle · Death per team
- Player of the Match leaders (AB de Villiers — 25)

---

## 📦 Data Source

The raw dataset is **not included** in this repository due to file size.  
Download it directly from Kaggle before running the SQL scripts:

> 📥 [IPL Dataset 2008–2025 — Kaggle](https://www.kaggle.com/datasets/kosuridurgesh/ipl-dataset-2008-2025)

Once downloaded, load the CSV into SQL Server as `dbo.IPL` using the staging table defined in `SQL Queries/ipl_dataset_create.sql`, then run `ipl_dataset_load_file.sql` to build the star schema.

---

## 🛠️ Tech Stack

| Layer | Tool |
|---|---|
| Data Storage | SQL Server |
| Data Modelling | T-SQL (star schema) |
| Visualisation | Power BI Desktop |
| Version Control | Git / GitHub |

---

## 📁 Repository Structure

```
ipl-powerbi-dashboard/
│
├── images/
│   ├── summary.png
│   ├── batting_analysis.png
│   ├── bowling_analysis.png
│   └── team_performance.png
│
├── SQL Queries/
│   ├── ipl_dataset_create.sql      # Staging table definition
│   └── ipl_dataset_load_file.sql   # Dimension & fact table build
│
├── ipl_dashboard.pbix              # Power BI file
├── .gitignore
└── README.md
```

---

## 💡 Key Insights

- **Mumbai Indians** lead all-time wins (151), followed by Chennai Super Kings (142)
- **Caught** is the dominant dismissal type at ~63% of all wickets
- Teams chasing win **54%** of the time — a slight edge for chasing sides across IPL history
- **Run rates have climbed** consistently from 7.2 (2009) to 8.6 (2023), reflecting T20 evolution
- **SP Narine** stands out in the scatter as an outlier — high wickets at the lowest economy (6.85)
- Powerplay dot ball % (47%) is significantly higher than death overs (31%), confirming batters attack in the final stages

---

## 👤 Author

**Yuvaraj Murugan** — Data Analyst
