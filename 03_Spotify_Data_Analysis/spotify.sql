-- create table
DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

SELECT COUNT(*)  FROM spotify;

SELECT COUNT(DISTINCT artist)  FROM spotify;

SELECT DISTINCT album_type FROM spotify;

SELECT MAX(duration_min) FROM spotify;

SELECT MIN(duration_min) FROM spotify;

SELECT * FROM spotify
WHERE duration_min = 0;


DELETE FROM spotify
WHERE duration_min = 0;

SELECT * FROM spotify
WHERE duration_min = 0;

SELECT MIN(duration_min) FROM spotify;

SELECT DISTINCT channel FROM spotify;

SELECT DISTINCT most_played_on FROM spotify;

--------------------------------------------
----Data analysis - Easy category
--------------------------------------------


---Q.1 Retrive the names of all tracks that have more than 1 billion streams.


SELECT * FROM spotify

WHERE "stream" > 1000000000;

---Q.2 List all albums along with their respective artists.


SELECT DISTINCT album,artist
FROM spotify
ORDER BY 1

SELECT DISTINCT album
FROM spotify
ORDER BY 1


----Q.3 Get the total no of comments for tracks where licensed = TRUE.

---SELECT DISTINCT licensed FROM spotify;

SELECT
 SUM(comments) as total_comments
 FROM spotify
WHERE licensed = 'true';


----Q.4 Find all tracks that belong to the album type single.

--ISLIKE is used when we dont know the attributes how they written capital_letter small_letter.

SELECT * FROM  spotify
WHERE album_type = 'single';


----Q.5 Count the total no of track of each artist

SELECT 
  artist ,---1
  COUNT(*) as total_no_of_songs ---2
  FROM spotify
  GROUP BY artist
  ORDER BY 2  DESC;


  ---Medium Level-------
/*
Calculate the average danceability of tracks in each album.
Find the top 5 tracks with the highest energy values.
List all tracks along with their views and likes where official_video = TRUE.
For each album, calculate the total views of all associated tracks.
Retrieve the track names that have been streamed on Spotify more than YouTube.*/


----Q.1 Calculate the average danceability of tracks in each album.

SELECT album,
AVG(danceability) as avg_danceability
FROM spotify
GROUP BY 1
ORDER BY 2 DESC;


----Q.2 Find the top 5 tracks with the highest energy values.

SELECT 
  track,
  MAX(energy)
  FROM spotify
  GROUP BY 1
  ORDER BY 2 DESC
  LIMIT 5;



----Q.3 List all tracks along with their views and likes where official_video = TRUE.

SELECT  
  track,
  MAX(views) as total_views,
  MAX(likes) as  total_likes
  FROM spotify
  WHERE official_video = 'true'
  GROUP BY 1
  ORDER BY 2 DESC;

  
----Q.4 For each album, calculate the total views of all associated tracks.

SELECT album,
 track,
 SUM(views) as total_views
 FROM spotify
 GROUP BY 1,2
 ORDER BY 3 DESC;


----Q.5 Retrieve the track names that have been streamed on Spotify more than YouTube.
SELECT *FROM
(SELECT 
track,
 COALESCE(SUM(CASE WHEN most_played_on = 'Youtube' THEN stream END),0) as streamed_on_youtube,
 COALESCE(SUM(CASE WHEN most_played_on = 'Spotify' THEN stream END),0) as streamed_on_spotify
 FROM spotify
 GROUP BY 1)AS t1

WHERE streamed_on_spotify > streamed_on_Youtube
AND 
streamed_on_Youtube <> 0
 

----------------------------------------------------
---Advanced Level
-----------------------------------------------------
/*Find the top 3 most-viewed tracks for each artist using window functions.
Write a query to find tracks where the liveness score is above the average.
Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.*/

  
-- Q.1-Find the top 3 most-viewed tracks for each artist using window functions.

WITH ranking_artist
AS
(SELECT 
 artist,
 track,
 SUM(views) as total_view,
 DENSE_RANK() OVER(PARTITION BY artist  ORDER BY SUM(views) DESC) as rank
 FROM spotify
 GROUP BY 1,2
 ORDER BY 1,3 DESC
 )
 SELECT*FROM  ranking_artist
 WHERE rank <=3

-- Q.2 Write a query to find tracks where the liveness score is above the average.

SELECT 
 artist,
 track,
 liveness
 FROM spotify
 where liveness > (SELECT AVG(liveness) FROM spotify)

 SELECT * FROM spotify


-- Q.3 Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.*/

WITH abc
as
(SELECT
 album,
 MAX(energy) as highest_energy,
 MIN(energy) as lowest_energy
 FROM spotify
 GROUP BY 1
 )
select
album,
highest_energy - loweSt_energy as energy_diff
FROM abc
ORDER BY 2 DESC

--Query optimization


EXPLAIN ANALYZE  -- et 7.97 ms pt 0.112ms
SELECT
    artist,
    track,
    views
FROM spotify
WHERE artist = 'Gorillaz'
  AND most_played_on = 'Youtube'
ORDER BY stream DESC
LIMIT 25;

