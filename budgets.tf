locals {
  budget_email = "promiseopah57@gmail.com"
  budgets      = [50, 100]
}

resource "aws_budgets_budget" "guard" {
  for_each     = toset([for b in local.budgets : tostring(b)])
  name         = "paysphere-guard-${each.key}"
  budget_type  = "COST"
  limit_amount = each.key
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [local.budget_email]
  }
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [local.budget_email]
  }
}
