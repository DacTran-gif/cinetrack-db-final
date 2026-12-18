USE cine_platform_group5;
SELECT title, release_year, original_language
FROM movies
WHERE release_year >= 2024
ORDER BY release_year DESC, title, movie_id;