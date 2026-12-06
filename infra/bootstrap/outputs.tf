# Outputs: valores que Terraform muestra al terminar y que se pueden consultar después.

output "state_bucket_name" {
  description = "Nombre del bucket del estado. Se usa en el backend de los demás módulos."
  value       = aws_s3_bucket.tfstate.bucket
}

output "state_bucket_region" {
  description = "Región del bucket del estado."
  value       = var.region
}
