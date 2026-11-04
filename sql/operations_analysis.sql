-- Call Center Operations Analytics
-- Author: Mahdi Taheri
-- Database: operations_analytics (MySQL 8+)
-- Public, simulated call-center dataset: 800 calls, five queues.
-- All queries are read-only. Run after importing and validating the CSV files.
-- Note: the original calls.started_at column may be TEXT; STR_TO_DATE handles this.

USE operations_analytics;

-- 1. Data quality and import validation
SELECT COUNT(*) AS total_calls,
       COUNT(DISTINCT id) AS distinct_call_ids,
       SUM(status = 'answered') AS answered_calls,
       SUM(status = 'abandoned') AS abandoned_calls
FROM calls;

-- 2. Main operational KPIs
SELECT COUNT(*) AS total_calls,
       SUM(status = 'answered') AS answered_calls,
       SUM(status = 'abandoned') AS abandoned_calls,
       ROUND(100.0 * SUM(status = 'answered') / NULLIF(COUNT(*),0),2) AS answer_rate_pct,
       ROUND(100.0 * SUM(status = 'abandoned') / NULLIF(COUNT(*),0),2) AS abandonment_rate_pct,
       ROUND(AVG(CASE WHEN status = 'answered' THEN handle_seconds END),2) AS aht_seconds,
       ROUND(AVG(CASE WHEN status = 'answered' THEN wait_seconds END),2) AS asa_seconds
FROM calls;

-- 3. Abandonment by queue
SELECT q.queue_name,
       COUNT(*) AS total_calls,
       SUM(c.status = 'abandoned') AS abandoned_calls,
       ROUND(100.0 * SUM(c.status = 'abandoned') / NULLIF(COUNT(*),0),2) AS abandonment_rate_pct
FROM calls c
JOIN queues q ON c.queue_id = q.id
GROUP BY q.id, q.queue_name
ORDER BY abandonment_rate_pct DESC;

-- 4. SLA, ASA and AHT by queue
-- Definition: SLA = all incoming calls answered in <= queue SLA seconds / all incoming calls.
SELECT q.queue_name,
       COUNT(*) AS total_calls,
       SUM(c.status = 'answered') AS answered_calls,
       SUM(c.status = 'answered' AND c.wait_seconds <= q.sla_seconds) AS calls_within_sla,
       ROUND(100.0 * SUM(c.status = 'answered' AND c.wait_seconds <= q.sla_seconds)
             / NULLIF(COUNT(*),0),2) AS service_level_pct,
       ROUND(AVG(CASE WHEN c.status = 'answered' THEN c.wait_seconds END),2) AS asa_seconds,
       ROUND(AVG(CASE WHEN c.status = 'answered' THEN c.handle_seconds END),2) AS aht_seconds
FROM calls c
JOIN queues q ON c.queue_id = q.id
GROUP BY q.id, q.queue_name
ORDER BY service_level_pct DESC;

-- 5. Hourly call volume and abandonment rate
SELECT HOUR(STR_TO_DATE(started_at, '%Y-%m-%d %H:%i:%s')) AS call_hour,
       COUNT(*) AS total_calls,
       SUM(status = 'abandoned') AS abandoned_calls,
       ROUND(100.0 * SUM(status = 'abandoned') / NULLIF(COUNT(*),0),2) AS abandonment_rate_pct
FROM calls
GROUP BY call_hour
ORDER BY call_hour;

-- 6. Queue x hour operational hotspots
-- HAVING >= 5 is a reporting filter, not a statistical significance guarantee.
SELECT q.queue_name,
       HOUR(STR_TO_DATE(c.started_at, '%Y-%m-%d %H:%i:%s')) AS call_hour,
       COUNT(*) AS total_calls,
       SUM(c.status = 'abandoned') AS abandoned_calls,
       ROUND(100.0 * SUM(c.status = 'abandoned') / NULLIF(COUNT(*),0),2) AS abandonment_rate_pct
FROM calls c
JOIN queues q ON c.queue_id = q.id
GROUP BY q.id, q.queue_name, call_hour
HAVING COUNT(*) >= 5
ORDER BY abandoned_calls DESC, abandonment_rate_pct DESC;

-- 7. Time to abandonment by queue
-- The column may have been imported as TEXT: blank strings are treated as NULL.
SELECT q.queue_name,
       COUNT(*) AS abandoned_calls,
       ROUND(AVG(CAST(NULLIF(TRIM(c.abandon_after_seconds),'') AS DECIMAL(10,2))),2)
           AS avg_time_to_abandon_seconds
FROM calls c
JOIN queues q ON c.queue_id = q.id
WHERE c.status = 'abandoned'
GROUP BY q.id, q.queue_name
ORDER BY avg_time_to_abandon_seconds DESC;
