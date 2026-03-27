create database indian_project;
use indian_project;


CREATE TABLE indian_oil_data (
    date DATE,
    day VARCHAR(15),
    month VARCHAR(15),
    quarter VARCHAR(5),
    year INT,
    open_price DECIMAL(10,4),
    high_price DECIMAL(10,4),
    low_price DECIMAL(10,4),
    close_price DECIMAL(10,4),
    adj_close DECIMAL(10,4),
    volume BIGINT
);



LOAD DATA INFILE
"C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Indian Oil Data.csv"
INTO TABLE indian_oil_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@date, day, month, quarter, year,
 open_price, high_price, low_price,
 close_price, adj_close, volume)
SET date = STR_TO_DATE(@date, '%m/%d/%Y');


INSERT INTO indian_oil_data

select  * from indian_oil_data;

/*1 In which year did Indian Oil stock have the highest average closing price? */

SELECT 
    YEAR,
    AVG(CLOSE_PRICE) AS AVG_CLOSE_PRICE
FROM INDIAN_OIL_DATA
GROUP BY YEAR
ORDER BY AVG_CLOSE_PRICE DESC
LIMIT 1;



/*2 Show all trading details for Fridays in May 2022 to analyze weekly performance. */

SELECT *
FROM INDIAN_OIL_DATA
WHERE YEAR = 2022
  AND MONTH = 'MAY'
  AND DAY = 'FRIDAY'
ORDER BY OPEN_PRICE DESC;



/* 3 What is the highest and lowest closing price recorded in the dataset? */

SELECT 
    MAX(CLOSE_PRICE) AS MAXIMUM_PRICE,
    MIN(CLOSE_PRICE) AS MINIMUM_PRICE
FROM INDIAN_OIL_DATA;



/* 4   Find Which Year (2018–2023) Had the Highest Average Closing Price */ 
WITH yearly_avg AS (
    SELECT year,
           AVG(close_price) AS avg_close
    FROM indian_oil_data
    WHERE year BETWEEN 2018 AND 2023
    GROUP BY year
)
SELECT *
FROM yearly_avg
WHERE avg_close = (
    SELECT MAX(avg_close) FROM yearly_avg
);


/*5   Which year had the highest total trading volume? */

SELECT 
    YEAR,
    SUM(VOLUME) AS TOTAL_VOLUME
FROM INDIAN_OIL_DATA
GROUP BY YEAR
ORDER BY TOTAL_VOLUME DESC;



/* 6 Find Days Where Price Jumped More Than 5% From Previous Day */  
SELECT *
FROM (
    SELECT date, close_price,
           LAG(close_price) OVER (ORDER BY date) AS prev_close,
           ((close_price - LAG(close_price) 
             OVER (ORDER BY date))
           / LAG(close_price) 
             OVER (ORDER BY date)) * 100 AS pct_change
    FROM indian_oil_data
) t
WHERE pct_change > 5;


/* 7 How many trading days were there in each month? */

SELECT 
    YEAR,
    MONTH,
    COUNT(*) AS TRADING_DAYS
FROM INDIAN_OIL_DATA
GROUP BY YEAR, MONTH
ORDER BY TRADING_DAYS DESC;



/* 8 */
 ALTER TABLE indian_oil_data
PARTITION BY RANGE (year) (
	PARTITION p2018 VALUES LESS THAN (2019),
    PARTITION p2019 VALUES LESS THAN (2020),
    PARTITION p2020 VALUES LESS THAN (2021),
    PARTITION p2021 VALUES LESS THAN (2022),
    PARTITION p2022 VALUES LESS THAN (2023),
    PARTITION p2023 VALUES LESS THAN (2024)
);
SELECT *
FROM indian_oil_data
WHERE year = 2018;



/* 9 Which year delivered the strongest average closing performance? */

SELECT 
    YEAR,
    AVG(CLOSE_PRICE) AS AVG_CLOSE_PRICE
FROM INDIAN_OIL_DATA
GROUP BY YEAR
ORDER BY AVG_CLOSE_PRICE DESC
LIMIT 1;



/* 10 In which year and month was the highest stock price recorded? */

SELECT 
    YEAR,
    MONTH,
    MAX(HIGH_PRICE) AS HIGHEST_HIGH_PRICE
FROM INDIAN_OIL_DATA
GROUP BY YEAR, MONTH
ORDER BY HIGHEST_HIGH_PRICE DESC
LIMIT 1;




/*11 Which year had the lowest average closing price? */

SELECT 
    YEAR,
    AVG(CLOSE_PRICE) AS LOWEST_AVG_CLOSE_PRICE
FROM INDIAN_OIL_DATA
GROUP BY YEAR
ORDER BY LOWEST_AVG_CLOSE_PRICE ASC
LIMIT 1;




