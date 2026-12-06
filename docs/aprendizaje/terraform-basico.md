# Terraform básico

Guía corta para seguir el proyecto. Se amplía a medida que aparecen conceptos nuevos.

## La idea
Escribís en archivos `.tf` **cómo querés que sea** la infraestructura (declarativo). Terraform compara eso con lo que existe en AWS y calcula los pasos para igualarlo.

## Vocabulario
| Término | Qué es | Ejemplo en este repo |
|---|---|---|
| **Provider** | Plugin que sabe hablar con una plataforma (AWS). | `providers.tf` |
| **Resource** | Algo que Terraform crea y administra. | `aws_s3_bucket.tfstate` |
| **Data source** | Lee información que ya existe; no crea nada. | `aws_caller_identity` |
| **Variable** | Valor de entrada que se puede cambiar. | `variables.tf` |
| **Local** | Valor calculado, para no repetir. | `local.bucket_name` |
| **Output** | Valor que Terraform muestra al terminar. | `state_bucket_name` |
| **Estado (state)** | Archivo que registra qué recursos reales corresponden a cada bloque del código. | `terraform.tfstate` |
| **Backend** | Dónde se guarda el estado (local o en S3). | `backend.tf.example` |
| **Lock file** | `.terraform.lock.hcl`: versión exacta del provider. Se versiona. | |

## Los comandos
| Comando | Qué hace | Cambia algo en AWS |
|---|---|---|
| `terraform init` | Prepara la carpeta: baja providers, conecta el backend. | No |
| `terraform fmt` | Ordena el formato del código. | No |
| `terraform validate` | Revisa sintaxis y referencias. | No |
| `terraform plan` | Muestra qué cambiaría. | No |
| `terraform apply` | Ejecuta los cambios. | **Sí** |
| `terraform destroy` | Borra todo lo administrado. | **Sí** |

## Cómo leer un plan
- `+` se crea, `~` se modifica, `-` se destruye, `-/+` se destruye y se vuelve a crear.
- La última línea resume: `Plan: X to add, Y to change, Z to destroy.`
- Regla práctica: si no esperabas un `destroy`, no hagas `apply`.

## Por qué el estado importa
Sin el estado, Terraform no sabe qué creó. Contiene los valores reales de los recursos, incluidos los secretos que se pasen a ellos. Por eso vive en un bucket privado, cifrado y con versionado, y no se sube a Git.
