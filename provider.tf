
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0.0"
    }
    datadog = {
      source = "DataDog/datadog"
     
    }
  }
  required_version = ">= 1.3.0"
}

provider "aws" {
  region  = "us-east-1"
  profile = var.account
}


provider "datadog" {
  api_key = "xxx"
  app_key = "yuyyyy"
 api_url = "https://api.datadoghq.eu/"
}


