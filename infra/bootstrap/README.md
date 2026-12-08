# Bootstrap: el bucket del estado

Crea, una sola vez, el bucket de S3 donde Terraform guardará su **estado** en la cuenta `finanzas-staging`. Es el primer módulo y el único que empieza con el estado en tu máquina. Contexto: [ADR 0001](../../docs/adr/0001-terraform-como-iac.md) e [issue #3](https://github.com/ftrabucco/personal-finance-infra/issues/3).

> **Estado: aplicado.** El bucket existe en `finanzas-staging` y el estado de este módulo ya vive en él, en `bootstrap/terraform.tfstate`. Los pasos de abajo quedan como referencia; no hace falta repetirlos. Para trabajar con este módulo desde una máquina nueva: `terraform init -backend-config="bucket=<nombre-del-bucket>"`.

Si es tu primera vez con Terraform, leé antes [docs/aprendizaje/terraform-basico.md](../../docs/aprendizaje/terraform-basico.md).

## Qué crea (6 recursos)
| Recurso | Para qué |
|---|---|
| `aws_s3_bucket` | El bucket. Con protección contra borrado accidental. |
| `aws_s3_bucket_versioning` | Guarda versiones anteriores del estado. |
| `aws_s3_bucket_server_side_encryption_configuration` | Cifrado en reposo (AES256, sin costo). |
| `aws_s3_bucket_public_access_block` | Bloquea cualquier acceso público. |
| `aws_s3_bucket_policy` | Rechaza pedidos que no usen HTTPS. |
| `aws_s3_bucket_lifecycle_configuration` | Borra versiones viejas a los 90 días. |

Costo estimado: centavos por mes (un archivo de estado pequeño, sin DynamoDB). No lo verifiqué con la calculadora.

## Paso a paso

Todo se corre desde esta carpeta (`infra/bootstrap`).

**1. Entrar a AWS y elegir el perfil.**
```bash
aws sso login --profile finanzas-staging
export AWS_PROFILE=finanzas-staging
aws sts get-caller-identity
```
Tiene que mostrar la cuenta de `finanzas-staging`. Si muestra otra, frená.

**2. `terraform init`**: descarga el provider de AWS y crea la carpeta `.terraform/` y el archivo `.terraform.lock.hcl`.
```bash
terraform init
```
Esperá un mensaje con `Terraform has been successfully initialized!`. El archivo `.terraform.lock.hcl` **sí se versiona** (fija la versión exacta del provider); la carpeta `.terraform/` no.

**3. Revisar el formato y la sintaxis.**
```bash
terraform fmt     # ordena el código; si cambia archivos, te los lista
terraform validate  # esperá: Success! The configuration is valid.
```

**4. `terraform plan`**: muestra qué haría, sin tocar nada. Es el paso más importante: leelo.
```bash
terraform plan -out=tfplan
```
Esperá al final: `Plan: 6 to add, 0 to change, 0 to destroy.` Cada recurso aparece con un `+` (se crea). Si ves `change` o `destroy`, algo no es lo esperado.

**5. `terraform apply`**: ejecuta exactamente el plan guardado.
```bash
terraform apply tfplan
```
Esperá `Apply complete! Resources: 6 added, 0 changed, 0 destroyed.` y los dos outputs.

**6. Guardar el estado del bootstrap en el bucket (migración).** Hoy el estado está en un archivo local (`terraform.tfstate`). Lo movemos al bucket que acabamos de crear.
```bash
BUCKET=$(terraform output -raw state_bucket_name)
cp backend.tf.example backend.tf
terraform init -migrate-state -backend-config="bucket=$BUCKET"
```
Terraform pregunta si querés copiar el estado al nuevo backend: respondé `yes`.

**7. Verificar y limpiar.**
```bash
aws s3 ls "s3://$BUCKET/bootstrap/"     # tiene que listar terraform.tfstate
rm -f terraform.tfstate terraform.tfstate.backup tfplan
terraform plan                          # esperá: No changes.
```

**8. Versionar lo que corresponde** en un PR chico: `.terraform.lock.hcl` y `backend.tf`. Nunca `terraform.tfstate`, `tfplan` ni `.terraform/` (ya están en `.gitignore`).

## Si algo sale mal
- *"BucketAlreadyExists"*: el nombre ya existe en AWS. Cambiá la variable `project`.
- *"Access Denied"* o credenciales vencidas: repetí el paso 1 (`aws sso login`).
- Cualquier otro error: pegá el mensaje completo en la conversación.
