# Telecom Billing & SLA Credit Analytics

A portfolio-ready analytics project designed to mirror a **telecom / satellite operator** environment similar to the kinds of business analyst and data analyst work seen in enterprise billing, invoicing, SLA credit calculation, and financial reporting.

## Project Story

Enterprise customers are billed monthly based on contracted service plus usage.  
When service uptime falls below the contractual SLA threshold, customers receive **service credits**.  
Finance and operations teams need a single view that can answer:

- Was the customer billed correctly?
- Did uptime fall below SLA?
- What credit should be applied?
- What is the **true adjusted revenue** after service credits?
- Which customers and months drive the most revenue leakage?

## Business Objective

Build a mini analytics solution that:

1. Reconciles **expected invoice amount vs actual billed amount**
2. Calculates **SLA credits** from uptime performance
3. Produces executive-ready visuals for:
   - revenue impact
   - SLA breach trends
   - billing discrepancy rates

## Folder Structure

- `contracts.csv` → customer contract and SLA terms
- `billing_sla_fact.csv` → core analytical fact table
- `invoices.csv` → invoice-level transactions
- `payments.csv` → customer payments
- `outage_log.csv` → SLA breach / outage log
- `analysis_queries.sql` → example SQL used for reconciliation and KPI reporting
- `visual_01_revenue_vs_adjusted.png`
- `visual_02_sla_breaches_by_customer.png`
- `visual_03_discrepancy_rate.png`

## Dataset Summary

- Customers: 8
- Billing periods: 12
- Billing fact rows: 96
- Total invoiced: **CAD 10,711,590.22**
- Total SLA credits: **CAD 297,591.27**
- Adjusted revenue: **CAD 10,413,998.95**
- SLA breach rate: **23.96%**
- Billing discrepancy rate: **19.79%**

## Example KPI Definitions

### 1) Billing Discrepancy
A record is flagged when the difference between expected invoice amount and actual invoice amount is materially large.

```text
billing_discrepancy_flag = ABS(actual_invoice_amount - expected_invoice_amount) > 1000
```

### 2) SLA Credit Logic
Tiered credit logic based on how far uptime falls below the SLA target.

```text
If uptime >= SLA target         → 0%
If uptime < SLA by up to 0.30   → 5%
If uptime < SLA by 0.31–0.80    → 10%
If uptime < SLA by > 0.80       → 15%
```

### 3) Adjusted Revenue
```text
adjusted_revenue = actual_invoice_amount - sla_credit_amount
```

## Suggested Power BI Dashboard Pages

### Page 1 — Executive Summary
Cards:
- Total Invoiced
- Total SLA Credits
- Adjusted Revenue
- Breach Rate
- Discrepancy Rate

Charts:
- Monthly Revenue vs Adjusted Revenue
- Billing Discrepancy Rate by Month

### Page 2 — Customer Risk View
- SLA Breaches by Customer
- Top customers by credit amount
- Table with invoice variance, credit %, adjusted revenue

### Page 3 — Collections / Finance Ops
- Invoice status breakdown
- Balance due by customer
- Payment trend by month

## Interview Narrative

Use this project to say:

> I built a telecom-style billing and SLA analytics model using SQL and reporting logic to reconcile invoice amounts, automate service credit calculations, and quantify adjusted revenue after SLA breaches. I then summarized the output in executive dashboards to support finance and operations decision-making.

## Resume Bullet

- Built a telecom billing analytics model integrating billing, contract, outage, and payment data; automated SLA credit logic, surfaced invoice discrepancies, and produced revenue-adjustment dashboards for finance reporting

## Notes

This dataset is **synthetic** and created for portfolio/interview use, but it is structured to feel realistic enough for demos, GitHub, resume projects, and interview discussion.