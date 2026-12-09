# github-oidc: roles para la CI de Terraform

Crea el proveedor OIDC de GitHub y dos roles (`plan` y `apply`) en `finanzas-staging`. Diseño y motivos: [ADR 0007](../../docs/adr/0007-ci-terraform-con-oidc.md). Issue #4.

> Este módulo **no se pudo validar** desde la sesión de Claude (sin Terraform). Corré `fmt`, `validate` y `plan` en tu Mac antes de aplicar.

## Qué crea (6 recursos)
| Recurso | Para qué |
|---|---|
| `aws_iam_openid_connect_provider` | IAM confía en los tokens que firma GitHub Actions. |
| `aws_iam_role` `plan` + 2 permisos (`ReadOnlyAccess` y política del estado) | Rol de los PR: lee la cuenta y el estado; no puede escribir recursos. |
| `aws_iam_role` `apply` + `AdministratorAccess` | Rol del apply: solo lo asume el environment `staging` de GitHub. |

(IAM y OIDC no tienen costo.)

## Paso a paso (desde esta carpeta, con el perfil SSO)
```bash
aws sso login --profile finanzas-staging
export AWS_PROFILE=finanzas-staging
aws sts get-caller-identity          # tiene que ser la cuenta finanzas-staging

BUCKET=$(terraform -chdir=../bootstrap output -raw state_bucket_name)
terraform init -backend-config="bucket=$BUCKET"
terraform fmt && terraform validate
terraform plan -out=tfplan           # esperá: Plan: 6 to add, 0 to change, 0 to destroy.
terraform apply tfplan
terraform output                     # copiá los dos ARN
```
Este es el único `apply` manual: la CI todavía no existe para aplicarse a sí misma.

## Después
1. En GitHub, repo → Settings → Environments → crear `staging` con vos como *required reviewer*.
2. Settings → Secrets and variables → Actions → Variables: `AWS_PLAN_ROLE_ARN`, `AWS_APPLY_ROLE_ARN` y `TF_STATE_BUCKET`.
3. Seguimos con el workflow (`.github/workflows/terraform.yml`).

## Si la trust policy cambia
El claim `sub` del token de este repo lleva los IDs numéricos (`repo:ftrabucco@<id>/personal-finance-infra@<id>:pull_request`). Por eso hay dos variables con esos IDs. Cambiar la trust policy es un `apply` manual de este módulo (ver [ADR 0007](../../docs/adr/0007-ci-terraform-con-oidc.md)).
