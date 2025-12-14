-- 1. write a query that will return for each year the most popular rental film among
-- films released in one year

SELECT
    f.release_year,
    f.title,
    COUNT(*) AS rental_count
FROM rental r
         JOIN inventory i ON r.inventory_id = i.inventory_id
         JOIN film f ON i.film_id = f.film_id
GROUP BY f.release_year, f.film_id, f.title
HAVING COUNT(*) = (
    SELECT MAX(cnt)
    FROM (
             SELECT
                 COUNT(*) AS cnt
             FROM rental r2
                      JOIN inventory i2 ON r2.inventory_id = i2.inventory_id
                      JOIN film f2 ON i2.film_id = f2.film_id
             WHERE f2.release_year = f.release_year
             GROUP BY f2.film_id
         ) sub
)
ORDER BY f.release_year;


-- 2. Write a query that will return the Top-5 actors who have appeared in Comedies more than anyone else.

SELECT
    a.actor_id,
    a.first_name,
    a.last_name,
    COUNT(*) AS comedy_roles
FROM actor a
         JOIN film_actor fa ON a.actor_id = fa.actor_id
         JOIN film_category fc ON fa.film_id = fc.film_id
         JOIN category c ON fc.category_id = c.category_id
WHERE c.name = 'Comedy'
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY comedy_roles DESC
    LIMIT 5;

-- 3. Write a query that will return the names of actors who have not starred in "Action" films
SELECT
    a.actor_id,
    a.first_name,
    a.last_name
FROM actor a
WHERE a.actor_id NOT IN (
    SELECT fa.actor_id
    FROM film_actor fa
             JOIN film_category fc ON fa.film_id = fc.film_id
             JOIN category c ON fc.category_id = c.category_id
    WHERE c.name = 'Action'
);


-- 4. Write a query that will return the three most popular rental films by each genre

SELECT
    t.genre,
    t.title,
    t.rental_count
FROM (
         SELECT
             c.category_id,
             c.name AS genre,
             f.film_id,
             f.title,
             COUNT(*) AS rental_count
         FROM rental r
                  JOIN inventory i ON r.inventory_id = i.inventory_id
                  JOIN film f ON i.film_id = f.film_id
                  JOIN film_category fc ON f.film_id = fc.film_id
                  JOIN category c ON fc.category_id = c.category_id
         GROUP BY c.category_id, c.name, f.film_id, f.title
     ) t
WHERE (
          SELECT COUNT(*)
          FROM (
                   SELECT
                       COUNT(*) AS cnt
                   FROM rental r2
                            JOIN inventory i2 ON r2.inventory_id = i2.inventory_id
                            JOIN film f2 ON i2.film_id = f2.film_id
                            JOIN film_category fc2 ON f2.film_id = fc2.film_id
                   WHERE fc2.category_id = t.category_id
                   GROUP BY f2.film_id
                   HAVING COUNT(*) > t.rental_count
               ) x
      ) < 3
ORDER BY t.genre, t.rental_count DESC;


-- 5. Calculate the number of films released each year and cumulative total by the number of films.

select f.release_year,
       count(*) as film_per_year,
       (select count(*) from film where film.release_year <= f.release_year) as cumulative_total
from film f
group by release_year
order by release_year asc

-- 6. Calculate a monthly statistic based on "rental _date" field from "Rental" table
-- that for each month will show the percentage of "Animation" films from the total number of rentals.

SELECT
    DATE_TRUNC('month', r.rental_date) AS rental_month,
    COUNT(*) AS total_rentals,
    COUNT(CASE WHEN cat.name = 'Animation' THEN 1 END) AS animation_rentals,
    ROUND(
            COUNT(CASE WHEN cat.name = 'Animation' THEN 1 END)::numeric
                / COUNT(*) * 100,
            2
    ) AS animation_percentage
FROM rental r
         JOIN inventory i ON r.inventory_id = i.inventory_id
         JOIN film f ON i.film_id = f.film_id
         JOIN film_category fc ON f.film_id = fc.film_id
         JOIN category cat ON fc.category_id = cat.category_id
GROUP BY DATE_TRUNC('month', r.rental_date)
ORDER BY rental_month;

-- 7. Write a query that will return the names of actors who have starred in "Action" films more than in
-- "Drama" film.


SELECT
    a.actor_id,
    a.first_name,
    a.last_name
FROM actor a
WHERE (SELECT count(*)
       FROM film_actor fa
                JOIN film_category fc ON fa.film_id = fc.film_id
                JOIN category c ON fc.category_id = c.category_id
       WHERE c.name = 'Action' and  fa.actor_id = a.actor_id group by actor_id) >

      (SELECT count(*)
       FROM film_actor fa
                JOIN film_category fc ON fa.film_id = fc.film_id
                JOIN category c ON fc.category_id = c.category_id
       WHERE c.name = 'Drama' and  fa.actor_id = a.actor_id group by actor_id )

-- 8. Write a query that will return the top-5 customers who spent the most money watching Comedies.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(p.amount) AS total_spent
FROM customer c
         JOIN payment p ON c.customer_id = p.customer_id
         JOIN rental r ON p.rental_id = r.rental_id
         JOIN inventory i ON r.inventory_id = i.inventory_id
         JOIN film f ON i.film_id = f.film_id
         JOIN film_category fc ON f.film_id = fc.film_id
         JOIN category cat ON fc.category_id = cat.category_id
WHERE cat.name = 'Comedy'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC
    LIMIT 5;


-- 9. In the "Address" table, in the "address" field, the last word indicates the "type" of a street:
-- Street, Lane, Way, etc. Write a query that will return all types" of streets and the number of addresses related to this "type"
SELECT
    substring(address from '[^ ]+$') AS street_type,
    COUNT(*) AS address_number
FROM address
GROUP BY street_type;



-- 10. Write a query that will return a list of movie ratings,
-- indicate for each rating the total number of films with this rating, the top-3 categories by the number
-- of films in this category and the number of films in this category with this rating.


SELECT
    t.rating,
    t.total_films,
    t.category,
    t.category_films
FROM (
         SELECT
             f.rating,
             c.category_id,
             c.name AS category,
             COUNT(*) AS category_films,
             (
                 SELECT COUNT(*)
                 FROM film f2
                 WHERE f2.rating = f.rating
             ) AS total_films
         FROM film f
                  JOIN film_category fc ON f.film_id = fc.film_id
                  JOIN category c ON fc.category_id = c.category_id
         GROUP BY f.rating, c.category_id, c.name
     ) t
WHERE (
          SELECT COUNT(*)
          FROM (
                   SELECT
                       COUNT(*) AS cnt
                   FROM film f2
                            JOIN film_category fc2 ON f2.film_id = fc2.film_id
                   WHERE f2.rating = t.rating
                   GROUP BY fc2.category_id
                   HAVING COUNT(*) > t.category_films
               ) x
      ) < 3
ORDER BY t.rating, t.category_films DESC;
