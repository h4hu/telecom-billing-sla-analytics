-- Telecom Billing & SLA Credit Analytics Project
-- Example SQL for portfolio / interview walkthrough

-- 1) Core reconciliation model at customer + month level
WITH billing_base AS (
    SELECT
        customer_id,
        customer_name,
        billing_month,
        billable_usage_gb,
        actual_uptime_pct,
        sla_uptime_target_pct,
        expected_invoice_amount,
        actual_invoice_amount,
        CASE
            WHEN actual_uptime_pct >= sla_uptime_target_pct THEN 0.00
            WHEN actual_uptime_pct >= sla_uptime_target_pct - 0.30 THEN 0.05
            WHEN actual_uptime_pct >= sla_uptime_target_pct - 0.80 THEN 0.10
            ELSE 0.15
        END AS calc_credit_pct
    FROM billing_sla_fact
),
reconciled AS (
    SELECT
        customer_id,
        customer_name,
        billing_month,
        billable_usage_gb,
        actual_uptime_pct,
        sla_uptime_target_pct,
        expected_invoice_amount,
        actual_invoice_amount,
        ROUND(actual_invoice_amount * calc_credit_pct, 2) AS calc_sla_credit_amount,
        ROUND(actual_invoice_amount - (actual_invoice_amount * calc_credit_pct), 2) AS calc_adjusted_revenue,
        ROUND(actual_invoice_amount - expected_invoice_amount, 2) AS invoice_variance
    FROM billing_base
)
SELECT *
FROM reconciled
ORDER BY billing_month, customer_name;

-- 2) Monthly KPI summary
SELECT
    billing_month,
    COUNT(*) AS customer_months,
    ROUND(SUM(actual_invoice_amount), 2) AS total_invoiced,
    ROUND(SUM(sla_credit_amount), 2) AS total_sla_credits,
    ROUND(SUM(adjusted_revenue), 2) AS total_adjusted_revenue,
    ROUND(100.0 * AVG(CASE WHEN billing_discrepancy_flag THEN 1 ELSE 0 END), 2) AS discrepancy_rate_pct,
    ROUND(100.0 * AVG(CASE WHEN actual_uptime_pct < sla_uptime_target_pct THEN 1 ELSE 0 END), 2) AS sla_breach_rate_pct
FROM billing_sla_fact
GROUP BY billing_month
ORDER BY billing_month;

-- 3) Highest-value customers by SLA credits
SELECT
    customer_name,
    ROUND(SUM(actual_invoice_amount), 2) AS total_invoiced,
    ROUND(SUM(sla_credit_amount), 2) AS total_sla_credits,
    ROUND(100.0 * SUM(sla_credit_amount) / NULLIF(SUM(actual_invoice_amount), 0), 2) AS credit_as_pct_of_revenue
FROM billing_sla_fact
GROUP BY customer_name
ORDER BY total_sla_credits DESC;

-- 4) Unpaid / underpaid invoice view
SELECT
    i.invoice_id,
    i.customer_name,
    i.billing_month,
    i.invoice_amount,
    COALESCE(SUM(p.payment_amount), 0) AS amount_paid,
    ROUND(i.invoice_amount - COALESCE(SUM(p.payment_amount), 0), 2) AS balance_due,
    i.invoice_status
FROM invoices i
LEFT JOIN payments p
    ON i.invoice_id = p.invoice_id
GROUP BY
    i.invoice_id, i.customer_name, i.billing_month, i.invoice_amount, i.invoice_status
HAVING ROUND(i.invoice_amount - COALESCE(SUM(p.payment_amount), 0), 2) > 0
ORDER BY balance_due DESC;