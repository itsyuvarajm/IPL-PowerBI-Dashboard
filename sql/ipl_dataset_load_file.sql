-- ============================================================
-- IPL Dataset: Dimension & Fact Table Build
-- Description : Creates and populates the star-schema tables
--               (dim_date, dim_team, dim_venue, dim_players,
--               dim_match, fact_deliveries) from dbo.IPL.
-- Source Table : dbo.IPL  (loaded from raw_csv staging)
-- ============================================================

USE ipl_dataset;
GO


-- ============================================================
-- 1. dim_date
-- ============================================================
DROP TABLE IF EXISTS dim_date;

CREATE TABLE dim_date (
    date_key    INT PRIMARY KEY,    -- YYYYMMDD format, e.g. 20080418
    full_date   DATE        NOT NULL,
    day         TINYINT,
    month       TINYINT,
    month_name  VARCHAR(10),
    year        SMALLINT,
    day_of_week VARCHAR(10),
    quarter     TINYINT,
    season_year VARCHAR(10)         -- e.g. '2007/08'
);

INSERT INTO dim_date
SELECT DISTINCT
    CAST(CONVERT(VARCHAR(8), TRY_CAST(date AS DATE), 112) AS INT)   AS date_key,
    TRY_CAST(date AS DATE)                                           AS full_date,
    DAY(TRY_CAST(date AS DATE))                                      AS day,
    MONTH(TRY_CAST(date AS DATE))                                    AS month,
    DATENAME(MONTH, TRY_CAST(date AS DATE))                          AS month_name,
    YEAR(TRY_CAST(date AS DATE))                                     AS year,
    DATENAME(WEEKDAY, TRY_CAST(date AS DATE))                        AS day_of_week,
    DATEPART(QUARTER, TRY_CAST(date AS DATE))                        AS quarter,
    season                                                           AS season_year
FROM dbo.IPL
WHERE TRY_CAST(date AS DATE) IS NOT NULL;
GO


-- ============================================================
-- 2. dim_team
-- ============================================================
DROP TABLE IF EXISTS dim_team;

CREATE TABLE dim_team (
    team_key  INT IDENTITY(1,1) PRIMARY KEY,
    team_name VARCHAR(80) NOT NULL
);

INSERT INTO dim_team (team_name)
SELECT DISTINCT
    CASE
        -- Normalise franchise name changes
        WHEN team IN ('Royal Challengers Bangalore', 'Royal Challengers Bengaluru')
            THEN 'Royal Challengers Bangalore'
        WHEN team IN ('Rising Pune Supergiant', 'Rising Pune Supergiants')
            THEN 'Rising Pune Supergiants'
        ELSE team
    END AS team_name
FROM (
    SELECT DISTINCT batting_team AS team FROM dbo.IPL
    UNION
    SELECT DISTINCT bowling_team            FROM dbo.IPL
) AS t;
GO


-- ============================================================
-- 3. dim_venue
-- ============================================================
DROP TABLE IF EXISTS dim_venue;

CREATE TABLE dim_venue (
    venue_key  INT IDENTITY(1,1) PRIMARY KEY,
    venue_name VARCHAR(120),
    city       VARCHAR(50)
);

INSERT INTO dim_venue (venue_name, city)
SELECT DISTINCT
    venue,
    city
FROM dbo.IPL;
GO


-- ============================================================
-- 4. dim_players
-- ============================================================
DROP TABLE IF EXISTS dim_players;

CREATE TABLE dim_players (
    player_key  INT IDENTITY(1,1) PRIMARY KEY,
    player_name VARCHAR(100) NOT NULL
);

INSERT INTO dim_players (player_name)
SELECT DISTINCT batter FROM dbo.IPL
UNION
SELECT DISTINCT bowler  FROM dbo.IPL;
GO


-- ============================================================
-- 5. dim_match
-- ============================================================
DROP TABLE IF EXISTS dim_match;

CREATE TABLE dim_match (
    match_key       INT IDENTITY(1,1) PRIMARY KEY,
    match_id        INT          NOT NULL,
    season          VARCHAR(30),
    stage           VARCHAR(30),
    match_number    VARCHAR(20),
    event_name      VARCHAR(80),
    toss_winner     VARCHAR(80),
    toss_decision   VARCHAR(10),
    match_won_by    VARCHAR(80),
    win_outcome     VARCHAR(40),
    player_of_match VARCHAR(100),
    result_type     VARCHAR(20),
    method          VARCHAR(10)
);

INSERT INTO dim_match
SELECT
    match_id,
    MIN(season)          AS season,
    MIN(stage)           AS stage,
    MIN(match_number)    AS match_number,
    MIN(event_name)      AS event_name,
    MIN(toss_winner)     AS toss_winner,
    MIN(toss_decision)   AS toss_decision,
    MIN(match_won_by)    AS match_won_by,
    MIN(win_outcome)     AS win_outcome,
    MIN(player_of_match) AS player_of_match,
    MIN(result_type)     AS result_type,
    MIN(method)          AS method
FROM dbo.IPL
GROUP BY match_id;
GO


-- ============================================================
-- 6. fact_deliveries
-- ============================================================
DROP TABLE IF EXISTS fact_deliveries;

CREATE TABLE fact_deliveries (
    delivery_id      INT IDENTITY(1,1) PRIMARY KEY,
    match_key        INT     NOT NULL REFERENCES dim_match(match_key),
    date_key         INT     NOT NULL REFERENCES dim_date(date_key),
    batter_key       INT     NOT NULL REFERENCES dim_players(player_key),
    bowler_key       INT     NOT NULL REFERENCES dim_players(player_key),
    batting_team_key INT     NOT NULL REFERENCES dim_team(team_key),
    bowling_team_key INT     NOT NULL REFERENCES dim_team(team_key),
    venue_key        INT     NOT NULL REFERENCES dim_venue(venue_key),
    innings          TINYINT,
    over_no          TINYINT,
    ball_no          TINYINT,
    runs_batter      TINYINT,
    bat_pos          TINYINT,
    runs_bowler      TINYINT,
    runs_extras      TINYINT,
    runs_total       TINYINT,
    is_valid_ball    BIT,
    extra_type       VARCHAR(30),
    wicket_kind      VARCHAR(30),
    player_out       VARCHAR(100)
);

INSERT INTO fact_deliveries
SELECT
    dm.match_key,
    CAST(CONVERT(VARCHAR(8), CAST(i.date AS DATE), 112) AS INT)  AS date_key,
    dp_bat.player_key                                             AS batter_key,
    dp_bowl.player_key                                            AS bowler_key,
    dt_bat.team_key                                               AS batting_team_key,
    dt_bowl.team_key                                              AS bowling_team_key,
    dv.venue_key,
    i.innings,
    i.[over]                                                      AS over_no,
    i.ball                                                        AS ball_no,
    i.runs_batter,
    i.bat_pos,
    i.runs_bowler,
    i.runs_extras,
    i.runs_total,
    CAST(i.valid_ball AS BIT)                                     AS is_valid_ball,
    i.extra_type,
    i.wicket_kind,
    i.player_out
FROM dbo.IPL AS i
JOIN dim_match   AS dm      ON i.match_id    = dm.match_id
JOIN dim_players AS dp_bat  ON i.batter      = dp_bat.player_name
JOIN dim_players AS dp_bowl ON i.bowler      = dp_bowl.player_name
JOIN dim_team    AS dt_bat  ON i.batting_team = dt_bat.team_name
JOIN dim_team    AS dt_bowl ON i.bowling_team = dt_bowl.team_name
JOIN dim_venue   AS dv      ON i.venue       = dv.venue_name;
GO


-- ============================================================
-- Quick Validation Selects  (comment out before production use)
-- ============================================================
/*
SELECT * FROM dbo.IPL;
SELECT * FROM dim_date;
SELECT * FROM dim_team;
SELECT * FROM dim_venue;
SELECT * FROM dim_players;
SELECT * FROM dim_match;
SELECT * FROM fact_deliveries;
*/
