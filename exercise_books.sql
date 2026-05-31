-- 1. Find the 10 longest books (by pages) in the database
SELECT
  title,
  pages
FROM
  books
ORDER BY
  pages DESC
LIMIT
  10;

-- 2. List all books published in 2020
SELECT
  title,
  author
FROM
  books
WHERE
  published_date = 2020;

-- 3. Find books with ratings between 4.5 and 5.0
SELECT
  title,
  average_rating
FROM
  books
WHERE
  average_rating BETWEEN 4.5 AND 5.0;

-- 4. Calculate the average number of pages for all books
SELECT
  AVG(pages) AS avg_pages
FROM
  books
WHERE
  pages IS NOT NULL;

-- 5. Find the total number of books published each year from 2015 to 2023
SELECT
  published_date,
  COUNT(*) AS number_of_books
FROM
  books
GROUP BY
  published_date
HAVING
  published_date BETWEEN 2015 AND 2023;

-- 6. What is the average rating of books with more than 500 pages?
SELECT
  AVG(average_rating)
FROM
  books
WHERE
  pages > 500;

-- 7. Find the top 10 most prolific authors (by number of books)
SELECT
  author,
  COUNT(*) AS num_of_books
FROM
  books
GROUP BY
  author
ORDER BY
  num_of_books DESC
LIMIT
  10;

-- 8. List authors who have an average book rating above 4.0 (minimum 5 books)
SELECT
  author,
  AVG(average_rating)
FROM
  books
GROUP BY
  author
HAVING
  AVG(average_rating) > 4.0
  AND COUNT(*) >= 5;

-- 9. Show the average pages per book for each year, but only for years with more than 1000 books
SELECT
  published_date,
  AVG(pages),
  COUNT(*) AS num_of_books
FROM
  books
GROUP BY
  published_date
HAVING
  COUNT(*) > 1000;

-- 10. Find all books that have more pages than the average.
SELECT
  title,
  pages
FROM
  books
WHERE
  pages > (
    SELECT
      AVG(pages)
    FROM
      books
  );

-- 11. List authors whose average rating is higher than the overall average rating.
SELECT
  author,
  AVG(average_rating)
FROM
  books
GROUP BY
  author
HAVING
  AVG(average_rating) > (
    SELECT
      AVG(average_rating)
    FROM
      books
  );

-- 12. Find books published in the same year as the highest-rated book.
SELECT
  title,
  published_date,
  average_rating
FROM
  books
WHERE
  published_date = (
    SELECT
      published_date
    FROM
      books
    ORDER BY
      average_rating DESC
    LIMIT
      1
  );

-- 13. Using a CTE, identify "prolific authors" (more than 20 books) and then find their highest-rated book
WITH
  cte_prolific_author AS (
    SELECT
      author
    FROM
      books
    GROUP BY
      author
    Having
      COUNT(*) > 20
  )
SELECT
  o.title,
  o.author,
  o.average_rating
FROM
  books o
WHERE
  o.author IN (
    SELECT
      author
    FROM
      cte_prolific_author
  )
  AND o.average_rating = (
    SELECT
      MAX(average_rating)
    from
      books
    where
      author = o.author
  );

-- 14. Create a CTE that categorizes books by length (Short: <200, Medium: 200-400, Long: >400 pages) and show the average rating for each category
WITH
  cte_categorizes_booksByLength AS (
    SELECT
      title,
      average_rating,
      CASE
        WHEN pages IS NULL THEN 'Unknown'
        WHEN pages > 400 THEN 'Long'
        WHEN pages >= 200 THen 'Medium'
        ELSE 'Short'
      END AS length_of_page
    FROM
      books
  )
SELECT
  length_of_page,
  AVG(average_rating)
FROM
  cte_categorizes_booksByLength
GROUP BY
  length_of_page;

-- 15. Write a CTE to find the best book (highest rating) for each year from 2010-2023, excluding books with less than 10 pages
WITH
  cte_bestBook_year AS (
    SELECT
      published_date as p_year,
      MAX(average_rating) as max_rating
    FROM
      books
    WHERE
      pages >= 10
      AND published_date BETWEEN 2010 AND 2023
    GROUP BY
      published_date
  )
SELECT
  published_date,
  title,
  average_rating
FROM
  books o
  JOIN cte_bestBook_year y ON o.published_date = y.p_year
  AND o.average_rating = y.max_rating
WHERE
  pages >= 10
ORDER BY
  o.published_date;

-- 16. Find authors who have written at least 10 books where EVERY single book has a rating within 0.5 points of their average rating (meaning they're incredibly consistent). Use CTEs and subqueries to solve this.
WITH
  cte_consistent_author AS (
    SELECT
      author,
      AVG(average_rating) as avg_rating
    FROM
      books
    GROUP BY
      author
    HAVING
      COUNT(*) >= 10
  )
SELECT
  author
FROM
  cte_consistent_author
WHERE
  author NOT IN (
    SELECT
      o.author
    FROM
      books o
      JOIN cte_consistent_author c ON o.author = c.author
    WHERE
      (o.average_rating - c.avg_rating) NOT BETWEEN -0.5 AND 0.5
  );

/*
17. Using subqueries and CTEs, identify books that have:
Below average page count for their year
Above average rating for short books (under 300 pages)
Written by authors who typically write long books (average > 400 pages)
*/
WITH
  cte_thinBook AS (
    SELECT
      published_date,
      AVG(pages) AS avg_pages
    FROM
      books
    GROUP BY
      published_date
  ),
  cte_avgRating_shortBook AS (
    SELECT
      AVG(average_rating) AS avg_rating
    FROM
      books
    WHERE
      pages < 300
  ),
  longBook_author AS (
    SELECT
      author
    FROM
      books
    GROUP BY
      author
    HAVING
      AVG(pages) > 400
  )
SELECT
  b.title,
  b.published_date,
  b.pages,
  b.average_rating,
  b.author
FROM
  books b
  JOIN cte_thinBook t ON b.published_date = t.published_date
  AND b.pages < t.avg_pages
  AND b.average_rating > (
    SELECT
      avg_rating
    FROM
      cte_avgRating_shortBook
  )
  AND b.author IN (
    SELECT
      author
    FROM
      longBook_author
  );

-- 18. Using CTEs, find the single most dominant author of each decade (1950s, 1960s, 1970s, etc.). "Dominant" means they had the most books with ratings above 4.0 in that decade. For ties, use total number of books as tiebreaker. Show the decade, author, number of highly-rated books, and their average rating for that decade.

WITH cte_author_stats AS (
  SELECT
    (CAST(published_date / 10 AS INT) * 10) AS decade,
    author,
    COUNT(CASE WHEN average_rating > 4.0 THEN 1 END) AS high_rated_cnt,
    COUNT(*) AS total_books_cnt,
    AVG(average_rating) AS avg_rating
  FROM books
  GROUP BY decade, author
),


cte_max_high AS (
  SELECT decade, MAX(high_rated_cnt) AS max_high_cnt
  FROM cte_author_stats
  GROUP BY decade
),


cte_final_winner_spec AS (
  SELECT 
    a.decade,
    a.high_rated_cnt,
    MAX(a.total_books_cnt) AS max_total_cnt
  FROM cte_author_stats a
  JOIN cte_max_high m ON a.decade = m.decade AND a.high_rated_cnt = m.max_high_cnt
  GROUP BY a.decade, a.high_rated_cnt
)


SELECT
  a.decade,
  a.author,
  a.high_rated_cnt AS number_of_highly_rated_books,
  a.avg_rating AS average_rating_for_that_decade
FROM
  cte_author_stats a

JOIN 
  cte_final_winner_spec f
  ON a.decade = f.decade 
  AND a.high_rated_cnt = f.high_rated_cnt 
  AND a.total_books_cnt = f.max_total_cnt
ORDER BY
  a.decade ASC;
/*
WITH
  cte_author AS (
    SELECT
      (published_date / 10) * 10 AS decade,
      author,
      COUNT(
        CASE
          WHEN average_rating > 4.0 THEN 1
        END
      ) AS cnt_high_rating,
      COUNT(*) AS cnt_total_books,
      AVG(average_rating) AS avg_rating
    FROM
      books
    GROUP BY
      decade,
      author
  ),
  cte_max_high_rated AS (
    SELECT
      decade,
      MAX(cnt_high_rating) AS cnt_max_high
    FROM
      cte_author
    GROUP BY
      decade
  )

SELECT
  a.decade,
  a.author,
  a.cnt_high_rating AS number_of_highly_rated_books,
  a.avg_rating AS average_rating_for_that_decade
FROM
  cte_author a
JOIN 
  cte_max_high_rated m 
  ON a.decade = m.decade AND a.cnt_high_rating = m.cnt_max_high
WHERE
  a.cnt_total_books = (
    SELECT MAX(sub.cnt_total_books)
    FROM cte_author sub
    WHERE sub.decade = a.decade AND sub.cnt_high_rating = a.cnt_high_rating
  )
ORDER BY
  a.decade ASC;
*/

