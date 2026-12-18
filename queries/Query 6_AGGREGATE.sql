USE cine_platform_group5;
SELECT t.theater_name, t.city,
       COUNT(v.walk_in_visit_id) AS paid_visits
FROM theaters AS t
LEFT JOIN screens AS s ON s.theater_id = t.theater_id
LEFT JOIN screenings AS sc ON sc.screen_id = s.screen_id
LEFT JOIN walk_in_visits AS v ON v.screening_id = sc.screening_id
GROUP BY t.theater_id, t.theater_name, t.city
HAVING COUNT(v.walk_in_visit_id) >= 2
ORDER BY paid_visits DESC, t.theater_id;