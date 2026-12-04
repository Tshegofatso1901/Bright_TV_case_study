-- Databricks notebook source
WITH Base_viewership AS
              (SELECT
              COALESCE (UserID0, userid4) AS User_id,-- combining two user ids into one
              From_UTC_Timestamp(RecordDate2, 'Africa/Johannesburg') AS RecordDate_SAST,--converting timestamp to SA time 
	          Channel2,
             `Duration 2`
FROM bright_tv_dataset.bright_tv_case_study.bright_tv_viewership 
),

Cleaned_viewership AS
( SELECT
              User_id,
              RecordDate_SAST,
              TO_DATE(RecordDate_SAST) AS watch_date, -- Convert a string into a date YYYY-MM=-DD 
              DAYNAME(TO_DATE(RecordDate_SAST))AS day_name, -- Extract the day name 
              MONTHNAME(TO_DATE(RecordDate_SAST)) AS month_name, -- Extracts the month name 
               YEAR(TO_DATE(RecordDate_SAST)) AS event_year, -- Extracts the year value 
               DAY(TO_DATE(RecordDate_SAST)) AS event_day, -- Extracts the day value 
               HOUR(RecordDate_SAST) AS Hour_of_day,--extracts hour of day
        CASE 
               WHEN DAYNAME(TO_DATE(RecordDate_SAST)) IN ('Sat', 'Sun') THEN '02. Weekend' 
               ELSE '01. Weekday' 
        END AS day_classification,

        date_format(RecordDate_SAST, 'HH:mm:ss') AS Watch_time,--converting date format to time
    CASE
        WHEN date_format(RecordDate_SAST, 'HH:mm:ss') BETWEEN '00:00:00' AND '05:59:59' THEN '01. Midnight'
        WHEN date_format(RecordDate_SAST, 'HH:mm:ss') BETWEEN '06:00:00' AND '11:59:59' THEN '02. Morning'
        WHEN date_format(RecordDate_SAST, 'HH:mm:ss') BETWEEN '12:00:00' AND '16:59:59' THEN '03. Afternoon'
        WHEN date_format(RecordDate_SAST, 'HH:mm:ss') BETWEEN '17:00:00' AND '23:59:59' THEN '04. Evening'
    END AS Time_of_day,

    
     `Duration 2`,
        DATE_FORMAT(`Duration 2`, 'HH:mm:ss') AS Duration,--converting duration into time format
(
    HOUR(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) +
    MINUTE(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) / 60.0 + --converting minutes to seconds
    SECOND(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) / 3600.0--converting seconds to minutes
) AS Duration_hours, 

        (
            HOUR(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) * 3600 + --converting hours to seconds
            MINUTE(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) * 60 + ---converting minutes to seconds
            SECOND(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss'))
        ) AS Duration_seconds,    

    CASE
        WHEN (HOUR(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) * 3600 + MINUTE(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) * 60 + SECOND(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss'))) BETWEEN 300 AND 1800 THEN '01. Low Usage (<30 min)'
        WHEN (HOUR(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) * 3600 + MINUTE(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) * 60 + SECOND(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss'))) BETWEEN 1801 AND 3599 THEN '02. Medium Usage (<60 min)'
        WHEN (HOUR(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) * 3600 + MINUTE(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss')) * 60 + SECOND(TO_TIMESTAMP(`Duration 2`, 'HH:mm:ss'))) >= 3600 THEN '03. High Usage (>60 min)'
        ELSE '04. No Usage'
    END AS Screen_time_bucket, 

      CASE --cleaning channel
        WHEN Channel2 IN ('SawSee','Sawsee') THEN 'SawSee'
        WHEN Channel2 IN ('SuperSport Live Events','Live on SuperSport', 'Supersport Live Events', 'DStv Events 1') THEN 'Live Events'
        ELSE Channel2
    END AS Tv_channel
FROM Base_viewership)

Select*
from Cleaned_viewership;