# Estos valores se cargan como variables del repo en GitHub (no se escriben en archivos del repo).

output "plan_role_arn" {
  description = "ARN del rol que asumen los PR para hacer terraform plan."
  value       = aws_iam_role.plan.arn
}

output "apply_role_arn" {
  description = "ARN del rol que asume el job de apply (environment con aprobación)."
  value       = aws_iam_role.apply.arn
}
