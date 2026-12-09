# Backend S3 desde el primer init (regla: todo módulo nuevo guarda su estado en el bucket).
# Configuración "parcial": el nombre del bucket lleva el ID de la cuenta, así que se pasa con
#   terraform init -backend-config="bucket=<nombre>"
terraform {
  backend "s3" {
    key          = "github-oidc/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}
