# Bitácora

Una entrada por sesión de trabajo, la más reciente arriba.

## 2026-12-08
- Se registra que el bootstrap de Terraform está **aplicado** por Fran en `finanzas-staging`: el bucket del estado existe con versionado, cifrado, bloqueo de acceso público, política solo HTTPS y lifecycle (6 recursos).
- El estado del propio bootstrap se **migró al bucket** (`bootstrap/terraform.tfstate`, con bloqueo por `use_lockfile`). `backend.tf` y `.terraform.lock.hcl` quedaron versionados en el PR #11. El estado local se borró.
- Desde ahora, todo módulo nuevo usa el backend S3 desde el primer `init`, con su propia `key` y el bucket pasado por `-backend-config` (no se escribe en el repo porque lleva el ID de la cuenta).
- Próximo paso de la fase 1: CI de Terraform con OIDC de GitHub (issue #4) o la alerta de presupuesto (issue #2).
- Acceso de Claude al GitHub Project 3: no disponible desde la sesión (GraphQL y la API de proyectos de usuario están bloqueadas). Sí puede leer y editar los issues de los repos del proyecto.

## 2026-12-06
- PR #1 mergeado. Se propone el módulo `infra/bootstrap` (bucket del estado) con README paso a paso y una guía básica de Terraform. Terraform v1.17.3 instalado en la Mac de Fran.
- Se decide cerrar (sin mergear) el PR #6 viejo de la API: su contenido ya estaba en master. Lo cierra Fran.
- No se pudo correr `terraform validate` desde la sesión de Claude (sin acceso al registro de Terraform): se valida en la Mac de Fran.

## 2026-12-03
- Se crea el repo y la estructura inicial: README, `CLAUDE.md`, ADRs 0001 a 0006, roadmap.
- Se revisaron los schedulers de la API: solo la generación diaria y la cotización consultan la base; reintentos, monitoreo y mantenimiento usan estado en memoria.
- Decisiones tomadas por Fran: Terraform; API Gateway como entrada; secretos por variables de entorno cargadas desde Terraform.

## 2026-12-02
- Organización de AWS, cuenta `finanzas-staging` e IAM Identity Center configurados; acceso por CLI con SSO verificado.
- Fase 0 mergeada en los repos de la API, el frontend y los tests (ver [roadmap](roadmap.md)).
