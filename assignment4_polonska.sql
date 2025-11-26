-- create table for json reviews

DROP TABLE IF EXISTS reviews_json;

CREATE TABLE reviews_json AS
SELECT *
FROM read_json_auto('C:\Users\polok\Downloads\steam_2025_5k-dataset-reviews_20250901 (2).json\steam_2025_5k-dataset-reviews_20250901.json',
     maximum_object_size = 500000000);

-- create table for json games

DROP TABLE IF EXISTS games_json;

CREATE TABLE games_json AS
SELECT *
FROM read_json_auto('C:\Users\polok\Downloads\steam_2025_5k-dataset-games_20250831 (2).json\steam_2025_5k-dataset-games_20250831.json',
     maximum_object_size = 500000000);


-- flatten reviews into the table and process

DROP TABLE IF EXISTS reviews;
SET memory_limit = '10GB';


CREATE TABLE reviews AS
SELECT
    CAST(json_extract(r.value, '$.appid') AS INT) AS appid,

    CAST(json_extract(r.value, '$.review_data.query_summary.num_reviews') AS INT) AS num_reviews,
    CAST(json_extract(r.value, '$.review_data.query_summary.review_score') AS INT) AS review_score,
    json_extract_string(r.value, '$.review_data.query_summary.review_score_desc') AS review_score_desc,
    CAST(json_extract(r.value, '$.review_data.query_summary.total_positive') AS INT) AS total_positive,
    CAST(json_extract(r.value, '$.review_data.query_summary.total_negative') AS INT) AS total_negative,
    CAST(json_extract(r.value, '$.review_data.query_summary.total_reviews') AS INT) AS total_reviews,

    json_extract_string(r2.value, '$.recommendationid') AS recommendationid,
    json_extract_string(r2.value, '$.language') AS language,
    json_extract_string(r2.value, '$.review') AS review_text,
    CAST(json_extract(r2.value, '$.timestamp_created') AS INT) AS timestamp_created,
    CAST(json_extract(r2.value, '$.timestamp_updated') AS INT) AS timestamp_updated,
    CAST(json_extract(r2.value, '$.voted_up') AS BOOLEAN) AS voted_up,
    CAST(json_extract(r2.value, '$.votes_up') AS INT) AS votes_up,
    CAST(json_extract(r2.value, '$.votes_funny') AS BOOLEAN) AS votes_funny,
    json_extract_string(r2.value, '$.weighted_vote_score') AS weighted_vote_score,
    CAST(json_extract(r2.value, '$.comment_count') AS INT) AS comment_count,
    CAST(json_extract(r2.value, '$.steam_purchase') AS BOOLEAN) AS steam_purchase,
    CAST(json_extract(r2.value, '$.received_for_free') AS BOOLEAN) AS received_for_free,
    CAST(json_extract(r2.value, '$.written_during_early_access') AS BOOLEAN) AS written_during_early_access,
    CAST(json_extract(r2.value, '$.primarily_steam_deck') AS BOOLEAN) AS primarily_steam_deck,

    json_extract_string(r2.value, '$.author.steamid') AS steamid,
    CAST(json_extract(r2.value, '$.author.num_games_owned') AS INT) AS num_games_owned,
    CAST(json_extract(r2.value, '$.author.num_reviews') AS INT) AS author_num_reviews,
    CAST(json_extract(r2.value, '$.author.playtime_forever') AS INT) AS playtime_forever,
    CAST(json_extract(r2.value, '$.author.playtime_last_two_weeks') AS INT) AS playtime_last_two_weeks,
    CAST(json_extract(r2.value, '$.author.playtime_at_review') AS INT) AS playtime_at_review,
    CAST(json_extract(r2.value, '$.author.last_played') AS INT) AS last_played
FROM reviews_json,
     json_each(reviews_json.reviews) AS r,
     json_each(json_extract(r.value, '$.review_data.reviews')) AS r2;


-- analytical part

-- how many games on average do stem players have

SELECT
    ROUND(AVG(num_games_owned)) AS avg_games_owned
FROM reviews;

-- what's the most popular language of the reviews

SELECT
    language,
    COUNT(*) AS review_count
FROM reviews
GROUP BY language
ORDER BY review_count DESC
LIMIT 10;

-- top 5 5 players by comment number

SELECT
    steamid,
    SUM(comment_count) AS total_comments,
FROM reviews
GROUP BY steamid
ORDER BY total_comments DESC
LIMIT 5;

-- top 5 players by total playtime

SELECT
    steamid,
    SUM(playtime_forever) AS total_playtime,
    COUNT(*) AS reviews_written
FROM reviews
GROUP BY steamid
ORDER BY total_playtime DESC
LIMIT 5;

SELECT
    ROUND(AVG(playtime_forever)) AS avg_playtime
FROM reviews;


-- top 5 most popular games by weighted_vote_score

SELECT
    appid,
    SUM(votes_up) AS total_votes_up,
    COUNT(*) AS reviews_count
FROM reviews
GROUP BY appid
ORDER BY total_votes_up DESC
LIMIT 5;



