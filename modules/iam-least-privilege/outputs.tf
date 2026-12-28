output "role_arn" {
  description = "Application role ARN."
  value       = aws_iam_role.application.arn
}

output "instance_profile_name" {
  description = "Application instance profile name."
  value       = aws_iam_instance_profile.application.name
}

