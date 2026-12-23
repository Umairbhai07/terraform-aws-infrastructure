# budget

Monthly AWS cost budget with two email alerts: when the forecast passes 80% and when actual spend passes 100%. The first two budgets in an account are free.

```hcl
module "budget" {
  source            = "../../modules/budget"
  name              = "app-monthly"
  monthly_limit_usd = 5
  alert_emails      = ["you@example.com"]
}
```

Alerts arrive by email. Check your spam folder the first time.
