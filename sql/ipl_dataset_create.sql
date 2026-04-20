-- ============================================================
-- IPL Dataset: Raw Staging Table
-- Description : Creates the raw_csv staging table to load
--               ball-by-ball IPL data before transformation.
-- ============================================================

USE ipl_dataset;
GO

-- --------------------------------------------------------
-- Drop & Recreate: raw_csv
-- --------------------------------------------------------
DROP TABLE IF EXISTS raw_csv;

CREATE TABLE raw_csv (
    row_id          NVARCHAR(MAX),
    match_id        NVARCHAR(MAX),
    date            NVARCHAR(MAX),
    match_type      NVARCHAR(MAX),
    event_name      NVARCHAR(MAX),
    innings         NVARCHAR(MAX),
    batting_team    NVARCHAR(MAX),
    bowling_team    NVARCHAR(MAX),
    over_no         NVARCHAR(MAX),
    ball            NVARCHAR(MAX),
    ball_no         NVARCHAR(MAX),
    batter          NVARCHAR(MAX),
    bat_pos         NVARCHAR(MAX),
    runs_batter     NVARCHAR(MAX),
    balls_faced     NVARCHAR(MAX),
    bowler          NVARCHAR(MAX),
    valid_ball      NVARCHAR(MAX),
    runs_extras     NVARCHAR(MAX),
    runs_total      NVARCHAR(MAX),
    extra_type      NVARCHAR(MAX),
    wicket_kind     NVARCHAR(MAX),
    player_out      NVARCHAR(MAX),
    venue           NVARCHAR(MAX),
    city            NVARCHAR(MAX),
    day             NVARCHAR(MAX),
    month           NVARCHAR(MAX),
    year            NVARCHAR(MAX),
    season          NVARCHAR(MAX),
    match_won_by    NVARCHAR(MAX),
    win_outcome     NVARCHAR(MAX),
    toss_winner     NVARCHAR(MAX),
    toss_decision   NVARCHAR(MAX),
    player_of_match NVARCHAR(MAX),
    stage           NVARCHAR(MAX),
    match_number    NVARCHAR(MAX),
    result_type     NVARCHAR(MAX),
    method          NVARCHAR(MAX)
);
GO
