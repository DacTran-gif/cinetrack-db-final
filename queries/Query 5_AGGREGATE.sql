USE cine_platform_group5;
SELECT 'Sep 2026' AS payment_month, COUNT(*) AS receipt_count, SUM(amount_paid_usd) AS collected_usd,
       ROUND(AVG(amount_paid_usd), 2) AS avg_receipt_usd
FROM payments
WHERE paid_at >= '2026-09-01' AND paid_at < '2026-10-01'
UNION ALL
SELECT 'Oct 2026', COUNT(*), SUM(amount_paid_usd), ROUND(AVG(amount_paid_usd), 2)
FROM payments
WHERE paid_at >= '2026-10-01' AND paid_at < '2026-11-01'
UNION ALL
SELECT 'Nov 2026', COUNT(*), SUM(amount_paid_usd), ROUND(AVG(amount_paid_usd), 2)
FROM payments
WHERE paid_at >= '2026-11-01' AND paid_at < '2026-12-01';