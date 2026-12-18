USE cine_platform_group5;
SELECT c.customer_name, g.gift_name, t.theater_name, DATE(r.redeemed_at) AS gift_date
FROM birthday_gift_redemptions AS r
JOIN customers AS c ON c.customer_id = r.customer_id
JOIN birthday_gifts AS g ON g.gift_id = r.gift_id
JOIN theaters AS t ON t.theater_id = r.theater_id
WHERE r.redeemed_at >= '2026-11-01' AND r.redeemed_at < '2026-12-01'
ORDER BY r.redeemed_at, r.redemption_id;