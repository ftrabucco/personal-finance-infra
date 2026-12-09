# El provider es el "traductor" entre Terraform y AWS.
# No se escribe ningún perfil acá: se usa el que esté en la variable de entorno AWS_PROFILE.
provider "aws" {
  region = var.region

  # Estas etiquetas se agregan solas a todo recurso que las admita.
  default_tags {
    tags = {
      project    = var.project
      env        = var.environment
      managed_by = "terraform"
    }
  }
}
