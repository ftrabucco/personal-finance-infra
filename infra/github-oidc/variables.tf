# Variables: valores que se pueden cambiar sin tocar el código.

variable "project" {
  description = "Nombre corto del proyecto. Se usa en etiquetas y en el nombre del bucket del estado."
  type        = string
  default     = "finanzas"
}

variable "environment" {
  description = "Ambiente de esta cuenta (staging o prod). También es el nombre del environment de GitHub que autoriza el apply."
  type        = string
  default     = "staging"
}

variable "region" {
  description = "Región de AWS del provider. IAM es global, pero el provider igual necesita una."
  type        = string
  default     = "us-east-1"
}

variable "github_repo" {
  description = "Repo de GitHub autorizado a asumir los roles, con formato dueño/nombre."
  type        = string
  default     = "ftrabucco/personal-finance-infra"
}

variable "github_owner_id" {
  description = "ID numérico del dueño del repo en GitHub. GitHub lo incluye en el claim sub del token (es público: gh api users/<dueño> --jq .id)."
  type        = number
  default     = 32945420
}

variable "github_repo_id" {
  description = "ID numérico del repo en GitHub. También va en el claim sub (gh api repos/<dueño>/<repo> --jq .id)."
  type        = number
  default     = 1481529697
}
