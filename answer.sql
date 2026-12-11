-- TYPE YOUR SQL QUERY BELOW
-- Timestamps are Unix seconds; dates are taken in UTC.
-- The Kanban board was released on 2018-06-02.

-- PART 1: Create a SQL query that maps out the daily average users before and after the feature change

-- 1a. Daily active users (distinct users who logged in) for every day in the data,
--     including days with no logins (counted as 0). Use this series for the graph.
WITH RECURSIVE days(day) AS (
  SELECT date(MIN(login_timestamp), 'unixepoch') FROM login_history
  UNION ALL
  SELECT date(day, '+1 day') FROM days
  WHERE day < (SELECT date(MAX(login_timestamp), 'unixepoch') FROM login_history)
),
daily_logins AS (
  SELECT date(login_timestamp, 'unixepoch') AS day,
         COUNT(DISTINCT user_id) AS active_users
  FROM login_history
  GROUP BY day
)
SELECT days.day,
       CASE WHEN days.day < '2018-06-02' THEN 'before' ELSE 'after' END AS period,
       COALESCE(daily_logins.active_users, 0) AS active_users
FROM days
LEFT JOIN daily_logins ON daily_logins.day = days.day
ORDER BY days.day;

-- 1b. Average daily active users before and after the release.
WITH RECURSIVE days(day) AS (
  SELECT date(MIN(login_timestamp), 'unixepoch') FROM login_history
  UNION ALL
  SELECT date(day, '+1 day') FROM days
  WHERE day < (SELECT date(MAX(login_timestamp), 'unixepoch') FROM login_history)
),
daily_logins AS (
  SELECT date(login_timestamp, 'unixepoch') AS day,
         COUNT(DISTINCT user_id) AS active_users
  FROM login_history
  GROUP BY day
)
SELECT CASE WHEN days.day < '2018-06-02' THEN 'before' ELSE 'after' END AS period,
       MIN(days.day) AS first_day,
       MAX(days.day) AS last_day,
       COUNT(*) AS days,
       ROUND(AVG(COALESCE(daily_logins.active_users, 0)), 2) AS avg_daily_active_users
FROM days
LEFT JOIN daily_logins ON daily_logins.day = days.day
GROUP BY period
ORDER BY first_day;


-- PART 2: Create a SQL query that indicates the number of status changes by card

-- 2a. Status changes per card. A row counts as a status change when the status
--     actually changed; the row that creates the card (oldStatus is empty) is not
--     a change. Cards with no changes are included with 0.
SELECT card.id AS card_id,
       card.name,
       card.status AS current_status,
       COUNT(card_change_history.cardID) AS status_changes
FROM card
LEFT JOIN card_change_history
  ON card_change_history.cardID = card.id
 AND card_change_history.oldStatus IS NOT NULL
 AND card_change_history.oldStatus <> ''
 AND card_change_history.oldStatus <> card_change_history.newStatus
GROUP BY card.id
ORDER BY status_changes DESC, card.id;

-- 2b. How many cards had each number of status changes (for the graph).
SELECT status_changes,
       COUNT(*) AS cards
FROM (
  SELECT card.id,
         COUNT(card_change_history.cardID) AS status_changes
  FROM card
  LEFT JOIN card_change_history
    ON card_change_history.cardID = card.id
   AND card_change_history.oldStatus IS NOT NULL
   AND card_change_history.oldStatus <> ''
   AND card_change_history.oldStatus <> card_change_history.newStatus
  GROUP BY card.id
)
GROUP BY status_changes
ORDER BY status_changes;
