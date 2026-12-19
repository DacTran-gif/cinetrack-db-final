USE cine_platform_group5;
-- Audits detect cross-row rules; these are not automatic write-time constraints.
-- Every count must be zero. Gift-month eligibility is a stated demo policy.

SELECT 'overlapping_agreements' AS audit_name, COUNT(*) AS violations
FROM subscriptions a JOIN subscriptions b
 ON a.customer_id=b.customer_id AND a.subscription_id<b.subscription_id
 AND (b.end_date IS NULL OR a.start_date<b.end_date)
 AND (a.end_date IS NULL OR b.start_date<a.end_date)
UNION ALL
SELECT 'overlapping_paid_periods' AS audit_name, COUNT(*) AS violations
FROM payments a JOIN payments b
 ON a.subscription_id=b.subscription_id AND a.payment_id<b.payment_id
 AND a.billing_period_start<DATE_ADD(b.billing_period_start, INTERVAL 1 MONTH)
 AND b.billing_period_start<DATE_ADD(a.billing_period_start, INTERVAL 1 MONTH)
UNION ALL
SELECT 'billing_period_outside_agreement' AS audit_name, COUNT(*) AS violations
FROM payments p JOIN subscriptions s ON s.subscription_id=p.subscription_id
 WHERE p.billing_period_start<s.start_date OR (s.end_date IS NOT NULL AND DATE_ADD(p.billing_period_start, INTERVAL 1 MONTH)>s.end_date)
UNION ALL
SELECT 'watch_without_paid_access' AS audit_name, COUNT(*) AS violations
FROM watch_sessions w WHERE NOT EXISTS (
 SELECT 1 FROM subscriptions s JOIN payments p ON p.subscription_id=s.subscription_id
 WHERE s.customer_id=w.customer_id AND p.subscription_id IS NOT NULL
 AND w.started_at>=s.start_date AND (s.end_date IS NULL OR w.started_at<s.end_date)
 AND w.started_at>=p.billing_period_start AND w.started_at<DATE_ADD(p.billing_period_start, INTERVAL 1 MONTH)
 AND p.paid_at<=w.started_at)
UNION ALL
SELECT 'watch_progress_over_runtime' AS audit_name, COUNT(*) AS violations
FROM watch_sessions w JOIN movies m ON m.movie_id=w.movie_id WHERE w.minutes_watched>m.duration_minutes
UNION ALL
SELECT 'subscription_before_registration' AS audit_name, COUNT(*) AS violations
FROM subscriptions s JOIN customers c ON c.customer_id=s.customer_id WHERE s.start_date<c.created_on
UNION ALL
SELECT 'subscription_payment_before_registration' AS audit_name, COUNT(*) AS violations
FROM payments p JOIN subscriptions s ON s.subscription_id=p.subscription_id
 JOIN customers c ON c.customer_id=s.customer_id WHERE p.paid_at<c.created_on
UNION ALL
SELECT 'payment_after_paid_month' AS audit_name, COUNT(*) AS violations
FROM payments WHERE subscription_id IS NOT NULL AND paid_at>=DATE_ADD(billing_period_start, INTERVAL 1 MONTH)
UNION ALL
SELECT 'rating_before_registration' AS audit_name, COUNT(*) AS violations
FROM ratings r JOIN customers c ON c.customer_id=r.customer_id WHERE r.rated_at<c.created_on
UNION ALL
SELECT 'walk_in_uses_wrong_receipt_type' AS audit_name, COUNT(*) AS violations
FROM walk_in_visits v JOIN payments p ON p.payment_id=v.payment_id WHERE p.subscription_id IS NOT NULL
UNION ALL
SELECT 'walk_in_receipt_without_visit' AS audit_name, COUNT(*) AS violations
FROM payments p LEFT JOIN walk_in_visits v ON v.payment_id=p.payment_id WHERE p.subscription_id IS NULL AND v.walk_in_visit_id IS NULL
UNION ALL
SELECT 'walk_in_payment_after_visit' AS audit_name, COUNT(*) AS violations
FROM walk_in_visits v JOIN payments p ON p.payment_id=v.payment_id WHERE p.paid_at>v.visited_at
UNION ALL
SELECT 'identified_visit_before_registration' AS audit_name, COUNT(*) AS violations
FROM walk_in_visits v JOIN customers c ON c.customer_id=v.customer_id WHERE v.visited_at<c.created_on
UNION ALL
SELECT 'gift_without_known_birth_date' AS audit_name, COUNT(*) AS violations
FROM birthday_gift_redemptions r JOIN customers c ON c.customer_id=r.customer_id WHERE c.date_of_birth IS NULL
UNION ALL
SELECT 'gift_outside_birthday_month' AS audit_name, COUNT(*) AS violations
FROM birthday_gift_redemptions r JOIN customers c ON c.customer_id=r.customer_id
 WHERE c.date_of_birth IS NOT NULL AND MONTH(c.date_of_birth)<>MONTH(r.redeemed_at)
UNION ALL
SELECT 'gift_before_registration' AS audit_name, COUNT(*) AS violations
FROM birthday_gift_redemptions r JOIN customers c ON c.customer_id=r.customer_id WHERE r.redeemed_at<c.created_on
UNION ALL
SELECT 'overlapping_screenings' AS audit_name, COUNT(*) AS violations
FROM screenings a JOIN screenings b ON a.screen_id=b.screen_id
 AND a.screening_id<b.screening_id AND a.starts_at<b.ends_at AND b.starts_at<a.ends_at
UNION ALL
SELECT 'screening_shorter_than_movie' AS audit_name, COUNT(*) AS violations
FROM screenings sc JOIN movies m ON m.movie_id=sc.movie_id
 WHERE TIMESTAMPDIFF(MINUTE,sc.starts_at,sc.ends_at)<m.duration_minutes
UNION ALL
SELECT 'visit_after_show_start', COUNT(*) FROM walk_in_visits v
JOIN screenings sc ON sc.screening_id=v.screening_id WHERE v.visited_at>sc.starts_at
UNION ALL
SELECT 'over_capacity', COUNT(*) FROM (
 SELECT sc.screening_id FROM screenings sc JOIN screens s ON s.screen_id=sc.screen_id
 JOIN walk_in_visits v ON v.screening_id=sc.screening_id
 GROUP BY sc.screening_id, s.capacity HAVING COUNT(*)>s.capacity
) AS crowded;

