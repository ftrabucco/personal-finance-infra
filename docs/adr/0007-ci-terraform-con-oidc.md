# 0007. CI de Terraform con OIDC de GitHub y dos roles

- Estado: Aceptado
- Fecha: 2026-12-08

## Contexto
Hoy `plan` y `apply` se corren a mano desde la Mac de Fran. Se quiere que el `plan` aparezca solo en cada PR y que el `apply` corra desde GitHub Actions al mergear, con aprobación humana. Restricciones:
- Sin access keys de larga duración (regla del repo y [ADR 0002](0002-cuentas-y-acceso.md)).
- El repo es público: no puede haber secretos ni IDs de cuenta en el código.
- Los agentes de IA no hacen `apply` (regla del repo): lo hace la CI o Fran.
- Costo: IAM, OIDC y STS no se cobran, y GitHub Actions es gratis en repos públicos.

## Opciones consideradas
1. **Access keys de un usuario IAM guardadas como secreto de GitHub.** Simple, pero es una clave permanente: si se filtra, sirve hasta que alguien la rote. Viola la regla del repo.
2. **OIDC de GitHub con un solo rol.** Sin claves, pero el mismo rol (con permisos de escritura) lo podría asumir cualquier PR, incluido uno malicioso o con un error.
3. **OIDC de GitHub con dos roles**: uno de solo lectura para los PR y otro con permisos de escritura que solo se asume desde un *environment* de GitHub con aprobación manual.
4. **Terraform Cloud / HCP.** Resuelve el `apply` remoto, pero agrega un servicio y una cuenta más para una sola persona.

## Decisión
Opción 3.
- **Proveedor de identidad OIDC** de GitHub (`token.actions.githubusercontent.com`) registrado en IAM de `finanzas-staging`.
- **Rol `terraform-plan`**: la trust policy solo acepta tokens de este repo (`repo:ftrabucco/personal-finance-infra:pull_request`). Permisos de solo lectura más acceso al bucket del estado. Lo usan los PR.
- **Rol `terraform-apply`**: la trust policy solo acepta tokens del *environment* `staging` de este repo. Permisos de escritura sobre lo que Terraform administra. Lo usa el `apply` tras el merge.
- **Aprobación manual**: el environment `staging` de GitHub exige a Fran como revisor antes de que el job corra.
- **Workflow**: en cada PR, `fmt -check`, `validate` y `plan` (publicado como comentario); al mergear a `main`, `plan` y `apply` con aprobación.
- Los ARN de los roles y el nombre del bucket van como **variables** del repo, no en el código.
- El módulo que crea el provider y los roles (`infra/github-oidc`) se aplica **una sola vez a mano**: la CI todavía no existe para aplicarse a sí misma. Después de eso, su estado vive en el bucket como el del bootstrap.

## Consecuencias
- Cero claves guardadas; las credenciales duran alrededor de una hora y están atadas al repo y al environment.
- El permiso del rol `apply` es amplio: conviene ajustarlo (menor privilegio) a medida que se sumen servicios, y en prod usar otro rol con sesión corta.
- Si alguien con permiso de escritura en el repo cambia el workflow, podría pedir el rol de `plan`: por eso ese rol es de solo lectura y el de `apply` exige la aprobación del environment.
- Cambiar el módulo `github-oidc` sigue siendo un `apply` manual (es el único caso).
- El claim `sub` del token de este repo lleva los IDs numéricos del dueño y del repo (`repo:<dueño>@<id>/<repo>@<id>:…`), así que las trust policies usan ese formato. Se descubrió imprimiendo los claims del token; la forma simple es rechazada.
- Los ARN de los roles y el nombre del bucket viven como *secrets* del repo (no variables), para que no aparezcan en los logs públicos; el ID de cuenta se tapa en los comentarios de plan.
- El apply por CI hoy es manual (`workflow_dispatch`) y solo para stacks que no sean `github-oidc`. El disparo al mergear a `main` se suma con el primer stack de la app.
- Evidencia que cambiaría la decisión: si se suma más gente al repo o a la cuenta, o si el `apply` desde la CI resulta más fricción que valor, se puede revisar.
