# Versiones: fijan con qué herramientas se puede correr este código.
terraform {
  # Terraform 1.10 o superior: trae el bloqueo del estado en S3 sin necesitar DynamoDB.
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # cualquier 6.x; no salta a la 7 sin que lo decidamos
    }
  }
}
