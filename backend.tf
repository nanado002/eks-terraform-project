# backend.tf
terraform {
  backend "s3" {
    bucket         = "happy-safe-terra-o1"
    key            = "terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "eks-terraform-state-locks"
    encrypt        = true
  }
}