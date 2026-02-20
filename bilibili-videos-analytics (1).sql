# Step 0: Cleaning Reset

DROP DATABASE IF EXISTS bilibili_chinaopen;

# Step 1: Creating the Database

CREATE DATABASE bilibili_chinaopen;
USE bilibili_chinaopen;

# Step 2: Selecting the Database

SELECT DATABASE();

# Step 3: Creating table bilibili_videos

CREATE TABLE bilibili_videos (
    video_id VARCHAR(50),
    title VARCHAR(500),
    category VARCHAR(100),
    tags VARCHAR(500),
    uploader VARCHAR(100),
    duration_seconds INT,
    view_count INT,
    like_count INT,
    comment_count INT,
    publish_date DATE,
    PRIMARY KEY (video_id, publish_date)
);

# Step 4: Describing bilibili_videos

DESCRIBE bilibili_videos;

# Step 5: Inserting Sample Data

INSERT INTO bilibili_videos VALUES
('BV1', 'AI Explained', 'Education', 'AI,ML', 'UploaderA', 600, 120000, 8000, 1200, '2024-03-15'),
('BV2', 'Anime Clip', 'Anime', 'Action', 'UploaderB', 300, 500000, 25000, 9000, '2024-05-20'),
('BV3', 'Music Remix', 'Music', 'DJ', 'UploaderC', 420, 300000, 15000, 4000, '2023-08-10');

# Step 6: Selecting from bilibili_videos

SELECT * FROM bilibili_videos;

# Step 7: Basic Analysis (Category Performance)

SELECT
  category,
  COUNT(*) AS videos,
  AVG(view_count) AS avg_views
FROM bilibili_videos
GROUP BY category;

# Step 8: Indexes 

CREATE INDEX idx_category ON bilibili_videos(category);
CREATE INDEX idx_views ON bilibili_videos(view_count);
CREATE INDEX idx_publish_date ON bilibili_videos(publish_date);

# Step 9: Showing index from bilibili videos

SHOW INDEX FROM bilibili_videos;

# Step 10: Window Functions (Rank videos inside each category)

SELECT
  video_id,
  title,
  category,
  view_count,
  RANK() OVER (PARTITION BY category ORDER BY view_count DESC) AS rank_in_category
FROM bilibili_videos;

# Step 11: Top video per category

SELECT*
FROM (
  SELECT
  video_id,
  category,
  view_count,
  ROW_NUMBER() OVER (PARTITION BY category ORDER BY view_count DESC) AS rnk
FROM bilibili_videos
) t
WHERE rn = 1;

# Step 12: Trend Analysis

SELECT
  YEAR(publish_date) AS year,
  COUNT(*) AS videos,
  AVG(view_count) AS avg_views
FROM bilibili_videos
GROUP BY YEAR(publish_date)
ORDER BY year;

# Step 13: Explaining and Index Usage

EXPLAIN
SELECT *
FROM bilibili_videos
WHERE category = 'Anime'
ORDER BY view_count DESC;

# Step 14: Partitioning using Composite PK

ALTER TABLE bilibili_videos
PARTITION BY RANGE (YEAR(publish_date)) (
  PARTITION p2023 VALUES LESS THAN (2024),
  PARTITION p2024 VALUES LESS THAN (2025),
  PARTITION pmax VALUES LESS THAN MAXVALUE
);

# Step 15: BI Value

CREATE VIEW category_dashboard AS
SELECT
  category,
  COUNT(*) AS videos,
  ROUND(AVG(view_count),0) AS avg_views,
  ROUND(AVG(like_count),0) AS avg_likes
FROM bilibili_videos
GROUP BY category;

# Step 16: Detecting Viral Videos (views > category average)

SELECT * 
FROM bilibili_videos v
WHERE view_count >
(
  SELECT AVG(view_count)
  FROM bilibili_videos
  WHERE category = v.category
);

# Step 17: Year-Over-Year Growth

SELECT
  year,
  total_views,
  total_views - LAG(total_views) OVER (ORDER BY year) AS growth
FROM (
  SELECT YEAR(publish_date) AS year,
         SUM(view_count) AS total_views
  FROM bilibili_videos
  GROUP BY year
) t;

# Step 18: Most Consistent Uploader

SELECT uploader,
       STDDEV(view_count) AS view_variance
FROM bilibili_videos
GROUP BY uploader
ORDER BY view_variance ASC;

# Step 19: Recommendation Query

SELECT
  video_id,
  title,
  category,
  view_count,
  publish_date,
  (
    view_count * 0.6 +
    like_count * 0.3 +
    DATEDIFF(CURDATE(), publish_date) * -0.1
  ) AS recommendation_score
FROM bilibili_videos
WHERE category = 'Anime'
ORDER BY recommendation_score DESC
LIMIT 10;



































