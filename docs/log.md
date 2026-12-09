# Bitácora

Una entrada por sesión de trabajo, la más reciente arriba.

## 2026-12-09
- CI de Terraform lista (issue #4, [ADR 0007](adr/0007-ci-terraform-con-oidc.md) aceptado): módulo `infra/github-oidc` aplicado a mano en `finanzas-staging` (proveedor OIDC de GitHub y roles `plan` y `apply`) y workflow `terraform.yml`.
- El plan corre en cada PR con el rol de solo lectura y se comenta en el PR. El apply se lanza a mano desde Actions y espera la aprobación de Fran en el environment `staging`. Apply de prueba sobre `bootstrap`: sin cambios, OK.
- Aprendido: el token de GitHub de este repo trae los IDs numéricos en el claim `sub`; la primera trust policy (formato simple) fue rechazada y se corrigió. Lo no sensible (ARN, bucket) va en secrets para no filtrar el ID de cuenta en logs públicos. Un `#` en un comando pegado en zsh no es comentario.
- Próximo paso: fase 2 (spike de base de datos, issue #6, o VPC sin NAT, issue #7). Pendiente: CloudTrail y restricción de regiones (issue #5).

## 2026-12-08
- Se registra que el bootstrap de Terraform está **aplicado** por Fran en `finanzas-staging`: el bucket del estado existe con versionado, cifrado, bloqueo de acceso público, política solo HTTPS y lifecycle (6 recursos).
- El estado del propio bootstrap se **migró al bucket** (`bootstrap/terraform.tfstate`, con bloqueo por `use_lockfile`). `backend.tf` y `.terraform.lock.hcl` quedaron versionados en el PR #11. El estado local se borró.
- Desde ahora, todo módulo nuevo usa el backend S3 desde el primer `init`, con su propia `key` y el bucket pasado por `-backend-config` (no se escribe en el repo porque lleva el ID de la cuenta).
- Alertas de costo (issue #2), configuradas **a mano en la consola** de la cuenta de administración, no con Terraform:
  - Budget mensual de 20 USD (plantilla de AWS) con una alerta nueva al 50 % de gasto real (10 USD), además de las existentes (85 % real, 100 % pronosticado y 100 % real). También existe el budget de gasto cero de 1 USD.
  - Cost Anomaly Detection con el monitor administrado `Default-Services-Monitor` (tipo servicios de AWS) y una suscripción de resumen diario con umbral de 5 USD y 10 % por encima de lo esperado (antes: 100 USD y 40 %, que nunca se hubiera disparado).
  - Root activó una única vez el acceso de IAM a la información de facturación; sin eso el usuario de SSO recibía "Activate IAM Access is not enabled". Root no se usa para nada más.
  - Los emails de destino no se registran en el repo.
- Próximo paso de la fase 1: CI de Terraform con OIDC de GitHub (issue #4). Pendiente opcional: pasar budgets y alertas a Terraform; los de la cuenta de administración necesitarían un estado propio.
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
