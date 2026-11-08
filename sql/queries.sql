-- NHS Waiting Times Project – SQL Analysis
-- Database: nhs_waiting
-- Tables: trust_monthly (history), hospitals (today), matches (patient moves)


-- Q1: Which 10 hospitals have the most patients waiting over 18 weeks?  (background)
SELECT provider_org_name AS hospital,
       waiting,
       over_18,
       ROUND((pct_within_18 * 100)::numeric, 1) AS on_time_pct
FROM hospitals
ORDER BY over_18 DESC
LIMIT 10;


-- Q2: Which regions of England are best and worst at seeing patients on time?  (RQ2)
SELECT region,
       SUM(waiting) AS waiting,
       ROUND((SUM(within_18) / SUM(waiting) * 100)::numeric, 1) AS on_time_pct
FROM trust_monthly
WHERE date = (SELECT MAX(date) FROM trust_monthly) AND region IS NOT NULL
GROUP BY region
ORDER BY on_time_pct;


-- Q3: Do hospitals in poorer areas wait longer? (1 = poorest, 10 = richest)  (RQ2)
SELECT imd_decile AS poverty_level,
       COUNT(*) AS hospitals,
       ROUND((AVG(pct_within_18) * 100)::numeric, 1) AS avg_on_time_pct
FROM hospitals
GROUP BY imd_decile
ORDER BY imd_decile;


-- Q4: Is England getting better or worse each month?  (background)
SELECT date,
       SUM(waiting) AS waiting,
       ROUND((SUM(within_18) / SUM(waiting) * 100)::numeric, 1) AS on_time_pct
FROM trust_monthly
GROUP BY date
ORDER BY date;


-- Q5: How many hospitals are High, Medium and Low alert?  (RQ4)
SELECT alert,
       COUNT(*) AS hospitals,
       SUM(at_risk) AS patients_at_risk
FROM hospitals
GROUP BY alert
ORDER BY patients_at_risk DESC;


-- Q6: Which busy hospitals send patients elsewhere, and how far?  (RQ1)
SELECT from_hospital AS old_hospital,
       COUNT(*) AS new_hospitals,
       SUM(patients) AS patients_moved,
       ROUND(AVG(km)::numeric, 1) AS avg_km
FROM matches
GROUP BY from_hospital
ORDER BY patients_moved DESC;


-- Q7: Do bigger hospitals see fewer patients on time? (hospital size)  (RQ2)
SELECT CASE
         WHEN waiting < 20000 THEN '1. Small (under 20k)'
         WHEN waiting < 50000 THEN '2. Medium (20k-50k)'
         ELSE '3. Large (over 50k)'
       END AS hospital_size,
       COUNT(*) AS hospitals,
       ROUND((AVG(pct_within_18) * 100)::numeric, 1) AS avg_on_time_pct
FROM hospitals
GROUP BY hospital_size
ORDER BY hospital_size;