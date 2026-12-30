resource "aws_secretsmanager_secret" "app" {
  name                    = "paysphere/production"
  description             = "PaySphere production app secrets (values set via CLI, never in Terraform)"
  recovery_window_in_days = 0
}

output "app_secret_arn" { value = aws_secretsmanager_secret.app.arn }
