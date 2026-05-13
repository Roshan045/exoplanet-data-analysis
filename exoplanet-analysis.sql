-- Exoplanet Data Analysis

-- Create planets table
CREATE TABLE planets (
    pl_name         TEXT,
    hostname        TEXT,
    discoverymethod TEXT,
    disc_year       INTEGER,
    disc_facility   TEXT,
    disc_telescope  TEXT,
    sy_snum         INTEGER,
    sy_pnum         INTEGER,
    pl_orbper       NUMERIC,
    pl_rade         NUMERIC,
    pl_bmasse       NUMERIC,
    pl_eqt          NUMERIC,
    pl_insol        NUMERIC,
    st_spectype     TEXT,
    st_teff         NUMERIC,
    sy_dist         NUMERIC,
    ra              NUMERIC,
    dec             NUMERIC
);

-- Count Number of entries -> 6286
SELECT COUNT(*) FROM planets;
-- Preview First 5 Data Entries
SELECT * FROM planets LIMIT 5;
-- See different discovery methods and order by most common
-- Transit is most successfull technique
SELECT discoverymethod, COUNT(*) AS total
FROM planets
GROUP BY discoverymethod
ORDER BY total DESC;
-- See total discoveries made each year -> 2014/16 jumps due to new data released at once
SELECT disc_year, COUNT(*) AS discoveries
FROM planets
GROUP BY disc_year
ORDER BY disc_year ASC;
-- Discoveries made by year broken down into methods
-- in 2010 Radial Velocity was overtaken by Transit as most popular method
SELECT disc_year, discoverymethod, COUNT(*) AS discoveries
FROM planets
GROUP BY disc_year, discoverymethod
ORDER BY disc_year ASC, discoveries DESC;
-- Keep running total of discoveries made by year
-- Show growth rate of discoveries made
SELECT disc_year,
       COUNT(*) AS yearly_discoveries,
       SUM(COUNT(*)) OVER (ORDER BY disc_year) AS cumulative_total
FROM planets
WHERE disc_year IS NOT NULL
GROUP BY disc_year
ORDER BY disc_year ASC;
-- Review which entries have null values
SELECT
    COUNT(*) AS total_planets,
    COUNT(pl_name) AS has_name,
    COUNT(hostname) AS has_hostname,
    COUNT(discoverymethod) AS has_method,
    COUNT(disc_year) AS has_disc_year,
    COUNT(disc_facility) AS has_facility,
    COUNT(disc_telescope) AS has_telescope,
    COUNT(sy_snum) AS has_star_count,
    COUNT(sy_pnum) AS has_planet_count,
    COUNT(pl_orbper) AS has_orb_period,
    COUNT(pl_rade) AS has_radius,
    COUNT(pl_bmasse) AS has_mass,
    COUNT(pl_eqt) AS has_temperature,
    COUNT(pl_insol) AS has_insolation,
    COUNT(st_spectype) AS has_spectype,
    COUNT(st_teff) AS has_star_temp,
    COUNT(sy_dist) AS has_distance,
    COUNT(ra) AS has_ra,
    COUNT(dec) AS has_dec
FROM planets;

-- Calculate % of discoveries made by top 9 facilities and sort rest into other
SELECT disc_facility,
       total_discoveries,
       ROUND(total_discoveries * 100.0 / (SELECT COUNT(*) FROM planets), 2) AS percentage
FROM (
    SELECT disc_facility,
           COUNT(*) AS total_discoveries,
           ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC) AS rank
    FROM planets
    GROUP BY disc_facility
) ranked
WHERE rank <= 9

UNION ALL

SELECT 'Other' AS disc_facility,
       COUNT(*) AS total_discoveries,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM planets), 2) AS percentage
FROM planets
WHERE disc_facility NOT IN (
    SELECT disc_facility
    FROM planets
    GROUP BY disc_facility
    ORDER BY COUNT(*) DESC
    LIMIT 9
)
ORDER BY total_discoveries DESC;
-- How many discoveries made by each method in each decade (and the percentage of discoveries made in a decade it accounts for)
SELECT 
    (disc_year / 10) * 10 AS decade,
    discoverymethod,
    COUNT(*) AS discoveries,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY (disc_year / 10) * 10), 2) AS pct_of_decade
FROM planets
WHERE disc_year IS NOT NULL
GROUP BY decade, discoverymethod
ORDER BY decade ASC, discoveries DESC;
-- Planet sizes by categories
SELECT
    CASE
        WHEN pl_rade < 0.8 THEN '1. Sub-Earth'
        WHEN pl_rade BETWEEN 0.8 AND 1.25 THEN '2. Earth-sized'
        WHEN pl_rade BETWEEN 1.25 AND 2.0 THEN '3. Super-Earth'
        WHEN pl_rade BETWEEN 2.0 AND 4.0 THEN '4. Mini-Neptune'
        WHEN pl_rade BETWEEN 4.0 AND 10.0 THEN '5. Sub-Neptune'
        WHEN pl_rade > 10.0 THEN '6. Gas Giant'
        ELSE 'Unknown'
    END AS size_category,
    COUNT(*) AS total,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM planets WHERE pl_rade IS NOT NULL), 2) AS percentage
FROM planets
WHERE pl_rade IS NOT NULL
GROUP BY size_category
ORDER BY size_category;
-- Planets grouped by habitability
SELECT habitability, COUNT(*) as total
FROM (
    SELECT 
        CASE
            WHEN pl_rade BETWEEN 0.8 AND 2.0 
             AND pl_eqt BETWEEN 180 AND 310
             AND pl_insol BETWEEN 0.25 AND 1.75
            THEN 'Strong Candidate'
            WHEN pl_rade BETWEEN 0.5 AND 2.5
             AND pl_eqt BETWEEN 150 AND 350
             AND pl_insol BETWEEN 0.1 AND 2.5
            THEN 'Possible Candidate'
            ELSE 'Unlikely'
        END AS habitability
    FROM planets
    WHERE pl_rade IS NOT NULL
      AND pl_eqt IS NOT NULL
      AND pl_insol IS NOT NULL
) subquery
GROUP BY habitability
ORDER BY total DESC;
-- Review Planets which could have strong habitability
SELECT * FROM (
    SELECT 
        pl_name,
        hostname,
        disc_year,
        disc_facility,
        pl_rade,
        pl_bmasse,
        pl_eqt,
        pl_insol,
        st_spectype,
        sy_dist,
        CASE
            WHEN pl_rade BETWEEN 0.8 AND 2.0 
             AND pl_eqt BETWEEN 180 AND 310
             AND pl_insol BETWEEN 0.25 AND 1.75
            THEN 'Strong Candidate'
            WHEN pl_rade BETWEEN 0.5 AND 2.5
             AND pl_eqt BETWEEN 150 AND 350
             AND pl_insol BETWEEN 0.1 AND 2.5
            THEN 'Possible Candidate'
            ELSE 'Unlikely'
        END AS habitability
    FROM planets
    WHERE pl_rade IS NOT NULL
      AND pl_eqt IS NOT NULL
      AND pl_insol IS NOT NULL
) subquery
WHERE habitability = 'Strong Candidate'
ORDER BY pl_rade ASC;

SELECT sy_pnum AS planets_in_system,
       COUNT(DISTINCT hostname) AS number_of_stars,
       ROUND(COUNT(DISTINCT hostname) * 100.0 / 
       (SELECT COUNT(DISTINCT hostname) FROM planets), 2) AS pct_of_all_stars
FROM planets
GROUP BY sy_pnum
ORDER BY sy_pnum ASC;

SELECT * FROM planets;

SELECT disc_year, discoverymethod, COUNT(*) AS discoveries
FROM planets
WHERE disc_year IS NOT NULL
GROUP BY disc_year, discoverymethod
ORDER BY disc_year ASC;