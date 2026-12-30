# PaySphere Infra

Terraform for PaySphere on AWS (eu-north-1): VPC, EKS, IRSA,
Secrets Manager, ECR. App code lives in promise1991/paysphere.
State: S3 backend + DynamoDB lock. Deploy via GitHub Actions OIDC, no static keys.
