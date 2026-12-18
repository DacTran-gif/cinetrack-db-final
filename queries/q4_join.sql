USE cine_platform_group5;
SELECT t.theater_name, s.screen_name, m.title, sc.starts_at, sc.ends_at
FROM screenings AS sc
JOIN screens AS s ON s.screen_id = sc.screen_id
JOIN theaters AS t ON t.theater_id = s.theater_id
JOIN movies AS m ON m.movie_id = sc.movie_id
WHERE sc.starts_at >= '2026-11-15' AND sc.starts_at < '2026-11-16'
ORDER BY t.theater_name ASC, s.screen_name ASC, sc.starts_at ASC;