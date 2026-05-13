# Exoplanet Discovery Trends Analysis

## Overview
An end-to-end data analysis project that covers 30 years of exoplanet discovery using the NASA Exoplanet Archive. The project investigates how discovery methods, telescope technology have evolved from 1992 to 2026 and reviews the potential habitability of discovered planets.

## Tools & Technologies
- **PostgreSQL** — database design, data loading, and SQL analysis
- **Tableau Public** — interactive dashboard and visualisations
- **Excel** — pivot table summaries and supporting charts

## Data Source
NASA Exoplanet Archive — PSCompPars (Planetary Systems Composite Parameters) table  
6,286 confirmed planets 
https://exoplanetarchive.ipac.caltech.edu

## Key Findings
- **Kepler dominates**: The Kepler telescope accounts for 44.29% of all confirmed exoplanet discoveries ever made
- **Transit Introduction**: Transit overtook Radial Velocity as the dominant discovery method in 2010
- **Bulk data release**: The 2014 and 2016 discovery spikes were not new breakthroughs but mass releases of data — 715 planets confirmed in a single announcement in 2014 
- **Planet Habitability**: Only 33 of 6,286 confirmed planets (0.5%) meet strict Earth-like conditions (rocky size, liquid water temperature range, and Earth-like stellar radiation)
- **Detection bias**: Mini-Neptune and Jupiter-sized planets are overrepresented (61% combined) as large planets are easier to detect due to their size

## SQL Analysis
Key queries written across two phases:

**Exploratory Analysis**
- Dataset overview and review of null values
- Discovery method distribution
- Yearly discovery counts and cumulative growth

**Core Analysis**
- Top discovery facilities with percentage share (UNION ALL, subquery)
- Method breakdown by decade (window functions, PARTITION BY)
- Planet size categorisation (CASE statements)
- Habitability filtering using multi-condition thresholds
- Multi-planet system distribution

## Dashboard
View the interactive Tableau dashboard here:  
[https://public.tableau.com/app/profile/roshan.patel2566/viz/exoplanets-dashboard/ExoplanetDashboard]

## Structure

exoplanet-analysis/
│
├── exoplanet_analysis.sql    # All SQL queries with comments
├── exoplanet_analysis.xlsx   # Excel pivot tables and charts
└── planets.csv               # Cleaned NASA dataset
