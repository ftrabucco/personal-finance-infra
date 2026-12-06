# PASO 2 (después del primer apply): guardar el estado de este mismo módulo en el bucket que acaba de crear.
# Se copia como backend.tf (ver README). Es una configuración "parcial": el nombre del bucket
# no está acá porque lleva el ID de la cuenta; se pasa al hacer terraform init.
terraform {
  backend "s3" {
    key          = "bootstrap/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true # bloqueo del estado con un archivo en S3
    encrypt      = true
  }
}
