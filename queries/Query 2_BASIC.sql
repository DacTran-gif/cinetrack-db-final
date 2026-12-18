USE cine_platform_group5;
SELECT plan_name, monthly_price_usd
FROM subscription_plans
WHERE monthly_price_usd < 15.00
ORDER BY monthly_price_usd, plan_id;