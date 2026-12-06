# Variables: valores que se pueden cambiar sin tocar el código.

variable "project" {
  description = "Nombre corto del proyecto. Se usa en el nombre del bucket y en las etiquetas."
  type        = string
  default     = "finanzas"
}

variable "environment" {
  description = "Ambiente al que pertenece esta cuenta (staging o prod)."
  type        = string
  default     = "staging"
}

variable "region" {
  description = "Región de AWS donde se crea el bucket del estado."
  type        = string
  default     = "us-east-1"
}
