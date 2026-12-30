terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  backend "s3" {
    bucket         = "paysphere-terraform-state-067079290351"
    key            = "paysphere/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "paysphere-terraform-lock"
    encrypt        = true
  }
}
provider "aws" {
  region = var.region
  default_tags { tags = local.tags }
}
