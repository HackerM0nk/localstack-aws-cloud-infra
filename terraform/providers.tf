terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  access_key                  = "test"
  secret_key                  = "test"
  region                      = "us-east-1"
  s3_use_path_style          = true
  skip_credentials_validation = true
  skip_metadata_api_check    = true
  skip_requesting_account_id  = true

  endpoints {
    ec2                = "http://localhost:4566"
    eks                = "http://localhost:4566"
    iam                = "http://localhost:4566"
    sts                = "http://localhost:4566"
    logs               = "http://localhost:4566"
    efs                = "http://localhost:4566"
    elasticloadbalancing = "http://localhost:4566"
  }
}