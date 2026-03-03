output "app_role_arn" {
  description = "IAM role ARN for Kubernetes service account annotation (IRSA)."
  value       = aws_iam_role.app.arn
}