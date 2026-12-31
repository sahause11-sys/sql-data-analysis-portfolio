CREATE DATABASE IF NOT EXISTS ott;
USE ott;
SHOW VARIABLES LIKE 'secure_file_priv';
-- TABLE 
DROP TABLE IF EXISTS netflix;
CREATE TABLE netflix
(
    show_id      VARCHAR(5),
    type         VARCHAR(10),
    title        VARCHAR(250),
    director     VARCHAR(550),
    cast        VARCHAR(1050),
    country      VARCHAR(550),
    date_added   VARCHAR(55),
    release_year INT,
    rating       VARCHAR(15),
    duration     VARCHAR(15),
    listed_in    VARCHAR(250),
    description  VARCHAR(550)
);


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 9.0/Uploads/netflix_titles.csv'
INTO TABLE netflix
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT * FROM netflix;

SET SQL_SAFE_UPDATES = 0;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- // Foundation Practice
-- Q1: COUNT the records 
SELECT COUNT(*) FROM netflix ; 

-- Q2: Retrieve all records from the table where the content is specifically a Movie
select * from netflix where type = 'Movie';

-- Q3:Find all content that was released in the year 2020.
select show_id , type , title , country , release_year from netflix where release_year = '2020';

-- Q4: Find all content where the country is India.
-- Has India 
SELECT show_id , type , title , country , release_year from netflix WHERE country LIKE '%India%';
-- Only India 
SELECT show_id , type , title , country , release_year from netflix WHERE country = 'India';

-- Q5: Find all content that has a content rating of TV-MA.
select show_id , type , title , rating ,country , release_year from netflix where rating = 'TV-MA';

-- Q6: Find all content that is classified as a Movie AND was released in or after the year 2021.
select * from netflix where type = 'Movie' AND release_year >= 2021;

-- Q7: Find all content where the director is not listed (i.e., the director field is missing/empty).
select *  from netflix WHERE director IS NUll or director = '' ;

-- Q8: Find all content where the duration is recorded as 1 Season.
select * from netflix where duration = '1 Season';

-- Q9: Find all content that includes the genre 'Comedies' in its listed_in column.
select * from netflix where listed_in LIKE '%Comedies%';

-- Q10: Find all content where the country column contains both 'India' and 'United States' (co-productions between both countries).
select * from netflix where country LIKE '%India%' AND country LIKE '%United States%';

-- Q11: Find all content that was added to Netflix in the year 2021 by looking at the string column date_added (e.g., 'September 25, 2021').
select show_id , type , title , release_year , substring_index(date_added,',',-1) as year_added from netflix where  substring_index(date_added,',',-1) = 2021;
-- or 
select show_id , type , title , release_year ,  date_added from netflix where date_added LIKE '%2021%';

-- Q12: Find all movies where the duration is between 90 and 120 minutes.
select show_id , type , title , duration from netflix where type = 'Movie' and duration BETWEEN 90 AND 120 ;

-- Q13: Count how many titles exist in the dataset for each content rating.
select rating , count(show_id) as count_acc_rating from netflix GROUP BY rating ORDER BY count(show_id) ASC ;

-- Q14: List the top 5 release years that have the highest total number of content releases, ordered from highest to lowest.
SELECT release_year , COUNT(show_id) as count_release_year from netflix group by release_year ORDER BY COUNT(show_id) DESC  LIMIT 5 ; 

-- Q15: Find all content where the title starts with the letter 'A'.
select * from netflix where title LIKE 'A%';

-- Q16: Find all content where the cast column contains the actor 'Anupam Kher'.
select * from netflix where cast LIKE '%Anupam Kher%';

-- Q17: Categorize content based on type: if it's a 'Movie', label it as 'Film', and if it's a 'TV Show', label it as 'Series'
SELECT title , type , (CASE WHEN type = 'Movie' THEN 'Film' WHEN type = 'TV Show' THEN 'Series' END ) AS category FROM netflix;

-- Q18: Find all content released between the years 2015 and 2018 (inclusive).
select * from netflix where release_year >= 2015 AND release_year <= 2018;

-- Q19: Find the top 3 countries with the highest count of content where the country is explicitly listed (i.e., excluding NULL or empty string values).
SELECT country , COUNT(show_id) as count_content from netflix GROUP BY country HAVING country IS NOT NULL AND country != '' ORDER BY COUNT(show_id) DESC LIMIT 3 ;

--  Q20: Find the total count of content added to Netflix for each year, sorted in descending order by the year added.
select TRIM(substring_index(date_added , ',', -1)) AS year_added , COUNT(show_id) as count from netflix WHERE TRIM(substring_index(date_added , ',', -1))   IS NOT NULL and TRIM(substring_index(date_added , ',', -1)) != ''
GROUP BY TRIM(substring_index(date_added , ',', -1))  ORDER BY COUNT(show_id) DESC ;

-- Q21: Find all content where the description contains the word 'family'.
select * from netflix where description like '%family%';

-- Q22: Find all content where the duration is recorded in Seasons  versus those recorded in Minutes.
select type , duration , COUNT(show_id ) as count from netflix group by type , duration order by count DESC;

-- Q23: Find all content directed by 'Rajiv Chilaka'.
select show_id , type , title ,cast ,country , release_year , substring_index(date_added,',',-1) as year_added , rating , duration from netflix where director like  '%Rajiv Chilaka%' ;

-- Q24: Find all content that was added to Netflix in the year 2020.
select show_id , type , title , cast , director , release_year , trim(substring_index(date_added,',',-1)) as year_added , substring_index(substring_index(date_added,',',1),' ',1) as month_added from netflix where trim(substring_index(date_added,',',-1)) = 2020 ;

-- Q25 Find all content that has no rating specified
select * from netflix where rating = '' or rating is null ; 

-- //Business Scenario

-- Count the total number of Movies vs TV Shows on Netflix.
select type, count(show_id ) as count_types from netflix group by type order by count_types DESC  ;

-- Find the most common rating for Movies and TV Shows separately.
with new as (select type , rating , count(show_id) as count , dense_rank() over(partition by type order by   count(show_id) DESC) as rnk from netflix group by type , rating) select * from new where rnk = 1 ;

-- List all Movies released in the year 2020.
select * from netflix where release_year = 2020 and type= 'Movie';

-- Find the top 5 countries with the most content on Netflix.
select trim(substring_index(country,',',1)) as new , count(show_id) as count from netflix where country IS NOT NULL AND country != ''  group by trim(substring_index(country,',',1))  order by count DESC LIMIT 5;

-- Identify the longest movie
select type , duration , CAST(TRIM(SUBSTRING_INDEX(duration, ' ', 1)) AS UNSIGNED)  as new from netflix where type = 'Movie' and duration like '%min%' group by type , duration ,CAST(TRIM(SUBSTRING_INDEX(duration, ' ', 1)) AS UNSIGNED) order by CAST(TRIM(SUBSTRING_INDEX(duration, ' ', 1)) AS UNSIGNED) DESC LIMIT 1 ;

-- Find all content added to Netflix in the last 5 years (relative to the latest year in date_added).
select type , release_year , date_added , CAST(TRIM(substring_index(date_added,',',-1)) AS UNSIGNED) as year_added from netflix where date_added IS NOT NULL AND date_added != '' AND  CAST(TRIM(substring_index(date_added,',',-1)) AS UNSIGNED) >= ( select max(CAST(TRIM(substring_index(date_added,',',-1)) AS UNSIGNED)) - 5 from netflix where date_added is not null and date_added != '')  ;

-- Find all Movies or TV Shows directed by 'Rajiv Chilaka'.
select type , title , director from netflix where director like '%Rajiv Chilaka%';

-- List all TV Shows that have more than 5 Seasons.
select type , title , duration   from netflix where type = 'TV Show' and duration like '%Season%' and  cast(trim(substring_index(duration , ' ',1)) as unsigned) >5 ;

-- Count the number of content items in each genre
select trim(substring_index(listed_in,',',1)) as genre   , COUNT(show_id) as count from netflix where listed_in is not null and listed_in != '' group by trim(substring_index(listed_in,',',1))  order by count desc;

-- Find each year and the average number of content releases per year for content created in India. Also return the top 5 years with the highest average content release.
with new as (select country , release_year , count(show_id) as count from netflix where country like '%India%' group by country , release_year ) select  country , release_year , count , (select round(avg(count)) from new ) as avg_count from new   order by count DESC LIMIT 5;

-- List all Movies that are Documentaries.
select title , type , listed_in , release_year from netflix where type = 'Movie' and listed_in like '%Documentaries%';

-- Find all content without a director
select * from netflix where director is null or director = '';

--  Find how many movies actor 'Salman Khan' appeared in last 10 years
select title , release_year , cast from netflix where cast like '%Salman Khan%' and type = 'Movie' and release_year >= ( select max(release_year) -10 from netflix ) order by release_year;

-- Find the top 10 actors who have appeared in the highest number of movies produced in India.
select trim(substring_index(cast,',',1)) as actor , count(*) as count from netflix where type = 'Movie' and cast != '' and cast is not null and country like '%India%'group by  trim(substring_index(cast,',',1)) order by count DESC LIMIT 10;

-- Categorize the content based on the presence of the keywords 'kill' and 'violence' in the description field. Label content containing these keywords as 'Bad' and all other content as 'Good'. Count how many items fall into each category.
with new as  (select (case WHEN description like '%kill%' or description like '%violence%' then 'Bad' else 'Good' END ) as category from netflix) select category , count(*) as count from new group by category ; 
