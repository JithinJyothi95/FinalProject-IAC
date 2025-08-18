terraform {
  required_version = ">= 1.4.6"
  required_providers {
    aws    = { source = "hashicorp/aws", version = ">= 5.0" }
    random = { source = "hashicorp/random", version = ">= 3.5" }
  }
  backend "local" {
    path = "terraform.tfstate"
  }
}