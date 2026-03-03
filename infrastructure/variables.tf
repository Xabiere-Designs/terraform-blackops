variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "localstack_endpoint" {
  type    = string
  default = "http://localhost:4566"
}

variable "cluster_name" {
  type    = string
  default = "candidate-challenge-cluster"
}

variable "account_id" {
  type    = string
  default = "123456789012"
}

variable "oidc_provider_url" {
  type    = string
  default = "oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE1234567890ABCDEF"
}

variable "oidc_provider_arn" {
  type    = string
  default = "arn:aws:iam::123456789012:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE1234567890ABCDEF"
}

variable "namespace" {
  type    = string
  default = "candidate-challenge"
}

variable "service_account_name" {
  type    = string
  default = "candidate-challenge-app"
}

variable "app_role_name" {
  type    = string
  default = "candidate-challenge-app-role"
}

variable "app_s3_policy_name" {
  type    = string
  default = "candidate-challenge-app-s3"
}