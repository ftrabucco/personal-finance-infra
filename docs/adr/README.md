# Decisiones de arquitectura (ADR)

Cada ADR registra una decisión, el contexto y las alternativas. Se numeran en orden y no se borran: si una decisión cambia, se crea un ADR nuevo que reemplaza al anterior.

| # | Decisión | Estado |
|---|---|---|
| [0001](0001-terraform-como-iac.md) | Terraform como IaC | Aceptado |
| [0002](0002-cuentas-y-acceso.md) | Cuentas AWS y acceso con Identity Center | Aceptado |
| [0003](0003-base-de-datos.md) | Base de datos: RDS o Aurora con pausa | Propuesto (spike) |
| [0004](0004-computo-y-entrada.md) | Cómputo Lambda y entrada con API Gateway | Aceptado, a revisar tras el spike |
| [0005](0005-red-sin-nat-y-secretos.md) | Red sin NAT, cotización del dólar y secretos | Aceptado |
| [0006](0006-schedulers.md) | Schedulers con EventBridge | Propuesto |
| [0007](0007-ci-terraform-con-oidc.md) | CI de Terraform con OIDC de GitHub y dos roles | Propuesto |

Para uno nuevo, copiar [0000-plantilla.md](0000-plantilla.md).
