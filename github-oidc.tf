data "aws_partition" "current" {}


resource "aws_iam_role" "github_plan" {
  name = "github-actions-paysphere-plan"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = data.aws_iam_openid_connect_provider.github.arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringLike = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = ["repo:promise1991*/paysphere-infra*:pull_request", "repo:promise1991*/paysphere-infra*:ref:refs/heads/main"]
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "github_plan_readonly" {
  role       = aws_iam_role.github_plan.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_partition.current.partition}:policy/ReadOnlyAccess"
}

resource "aws_iam_role_policy" "github_plan_state" {
  name = "terraform-state"
  role = aws_iam_role.github_plan.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
        Resource = ["arn:${data.aws_partition.current.partition}:s3:::paysphere-terraform-state-067079290351", "arn:${data.aws_partition.current.partition}:s3:::paysphere-terraform-state-067079290351/*"]
      },
      {
        Effect   = "Allow"
        Action   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem"]
        Resource = "arn:${data.aws_partition.current.partition}:dynamodb:eu-north-1:067079290351:table/paysphere-terraform-lock"
      }
    ]
  })
}

output "github_plan_role_arn" { value = aws_iam_role.github_plan.arn }
