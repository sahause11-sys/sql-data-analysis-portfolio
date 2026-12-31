CREATE DATABASE IF NOT EXISTS sql_mentor;
USE sql_mentor;

DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id INT PRIMARY KEY,
    user_id BIGINT,
    question_id INT,
    points INT,
    submitted_at VARCHAR(100),
    username VARCHAR(100)
);
-----------------------------------------------------------------------------------------------------------------------------------------------------------------
-- TABLE 
 SELECT * FROM users;
 -- COUNT
 SELECT COUNT(*) FROM users;
 
 -- List all distinct users and their stats. Return the user name, total submissions, and total points earned by each user.
 select  username , SUM(points) AS total_points , COUNT(DISTINCT id) AS total_submissions FROM users GROUP BY username  ORDER BY total_submissions DESC , total_points DESC;
 
 -- Calculate the daily average points for each user. For each day, calculate the average points earned by each user.
 select username , AVG(points) AS avg_points , DATE(submitted_at ) as daily   FROM users GROUP BY username , daily  ORDER BY avg_points DESC;
 -- OR 
 select username , AVG(points) AS avg_points , date_format(submitted_at , '%y-%m-%d' ) as daily   FROM users GROUP BY username , daily  ORDER BY avg_points DESC;

 -- Find the Top 3 Users with the Most Correct Submissions for Each Day. Identify the top 3 users with the most correct submissions (where points > 0) for each day.
 with new  as ( select username , DATE ( submitted_at) as daily , SUM( CASE WHEN points > 0 THEN 1 ELSE 0 END ) as correct_points from users group by username , daily ) , new_1  AS ( select username , daily , correct_points  , DENSE_RANK () OVER ( PARTITION BY daily ORDER BY correct_points DESC) as rnk from new ) SELECT * FROM new_1 WHERE rnk <= 3;
 
-- Find the Top 5 Users with the Highest Number of Incorrect Submissions. Run the corrected query above to check your results
with new as ( select username ,SUM(CASE WHEN points < 0 THEN 1 ELSE 0 END ) AS incorrect_submissions ,SUM(CASE WHEN points < 0 THEN points ELSE 0 END ) AS total_incorrect_points   from users GROUP BY username  ) , news as (select username ,incorrect_submissions , total_incorrect_points ,  DENSE_RANK() OVER(ORDER BY incorrect_submissions  DESC ) as rnk from new) select * from news where rnk <= 5; 
-- OR 
select username ,SUM(CASE WHEN points < 0 THEN 1 ELSE 0 END ) AS incorrect_submissions ,SUM(CASE WHEN points < 0 THEN points ELSE 0 END ) AS total_incorrect_points   from users GROUP BY username ORDER BY incorrect_submissions DESC LIMIT 5 ;

-- Find the Top 10 Performers for Each Week. Identify the top 10 users with the highest total points earned each week (hint: extract the week using
with new as (select username , SUM(points) as total_points , week(submitted_at) as weekly from users group by username , weekly) , new_1 as ( select * , DENSE_RANK() OVER(PARTITION BY weekly ORDER BY total_points DESC) as rnk from new ) select * from new_1 WHERE rnk <= 10 ; 

-- Calculate the total points earned by each user for each question_id. Return the username, question_id, and total_points earned by that user for that specific question.
select username , question_id , SUM(points) as total_points  from users GROUP BY username , question_id order by SUM(points) DESC;

-- Find all users who have submitted code at least 5 times, but overall have a negative total point balance across all their attempts.
select user_id , username , SUM(points) AS total_points , COUNT(DISTINCT id) AS times_submitted  from users GROUP BY user_id , username HAVING times_submitted >= 2 AND total_points < 0 ;

-- Find the single date on which the platform recorded the highest total volume of code submissions across all users.
select DATE(submitted_at) as date , COUNT(DISTINCT id) as tot_submissions from users GROUP BY  DATE(submitted_at) ORDER BY tot_submissions DESC LIMIT 1 ;
-- OR 
with new as ( select DATE(submitted_at) as date , COUNT(DISTINCT id) as tot_submissions from users GROUP BY date ) , new_1 AS( select date , tot_submissions ,  DENSE_RANK() OVER( ORDER BY tot_submissions DESC ) as rnk from new  ) select * from new_1 WHERE rnk= 1;

-- For each user, find their very first submission timestamp and their most recent submission timestamp.
select username , user_id , MIN(submitted_at) as first_submit ,  MAX(submitted_at) as last_submit from users GROUP BY user_id , username ;
-- OR 
select DISTINCT user_id , username , FIRST_VALUE(submitted_at) OVER( PARTITION BY user_id ORDER BY submitted_at ASC) as first_submit , FIRST_VALUE(submitted_at) OVER( PARTITION BY user_id ORDER BY submitted_at DESC) AS last_submit from users ;

-- Find the specific question_id that each user answered correctly (points > 0) on their very first successful attempt, along with the timestamp of that attempt.
select DISTINCT user_id , username , FIRST_VALUE(question_id) OVER(PARTITION BY user_id ORDER BY submitted_at ASC) as first_question_positive , FIRST_VALUE(submitted_at) OVER (PARTITION BY user_id ORDER BY submitted_at asc)  as timestamp from users WHERE points > 0 ; 

-- For each user who has at least one successful attempt (points > 0), find how many failed attempts (points <= 0) they submitted before hitting their very first successful attempt.
with new as ( select user_id , username,points  , SUM( CASE WHEN points > 0 THEN 1 ELSE 0 END) over(partition by user_id ORDER BY submitted_at ASC) as correct_points from users ) select user_id , username , COUNT(*) as failed_count from new WHERE points <= 0 AND correct_points = 0 GROUP BY user_id , username ;

-- Find the total points scored for each hour of the day (0 to 23) across all submissions to identify peak activity times.
select SUM(points) as tot_points , EXTRACT(HOUR from submitted_at) as hr from users GROUP BY  hr order by tot_points DESC;

-- Find all users whose total points are greater than the average points scored on a single submission.
select DISTINCT user_id , username , SUM(points) as tot_points from users GROUP BY user_id , username  HAVING tot_points >  ( SELECT AVG(points)as avg_points from users ) ORDER BY tot_points DESC;

-- Find all users whose total points (sum of all their earned points) are strictly higher than the average total points scored across all users.
with new as ( select user_id , username , SUM(points) as t_points from users GROUP BY user_id , username ) select user_id , username , t_points from new WHERE t_points > (select AVG(t_points) from new ) ;

-- Find all users who have only positive submissions (points > 0) and zero failed or penalty attempts (points <= 0).
with new as ( select user_id , username , SUM( CASE when points > 0 THEN 1 ELSE 0 END )  as c_points , SUM( CASE when points <=  0 THEN 1 ELSE 0 END ) as w_points  from users group by user_id , username ) select user_id , username from new where c_points  >= 1 and w_points = 0 GROUP BY user_id , username ; 

-- Find users who scored negative or zero points on their very first submission, but eventually went on to reach a total score of at least 100 points.
with new as ( select user_id , username , points ,submitted_at ,SUM(points) OVER(PARTITION BY user_id) as total, SUM(CASE WHEN points <= 0 THEN 1 ELSE 0 END ) OVER ( PARTITION BY user_id ORDER BY submitted_at ASC ) as incorrect_point from users ) , new_1 as (select user_id , username ,points , incorrect_point , total , dense_rank() over(partition by user_id order by submitted_at) as rnk from new) select * from new_1 where total >= 100 AND rnk = 1 AND points <= 0 ; 

