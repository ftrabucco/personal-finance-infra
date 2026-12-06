# 0001. Terraform como IaC

- Estado: Aceptado
- Fecha: 2026-12-03

## Contexto
Toda la infraestructura tiene que quedar en código, revisable por PR y reproducible. Además de migrar la app, el proyecto sirve para mostrar prácticas de DevOps/SRE y preparar el AWS SAA.

## Opciones consideradas
1. **CloudFormation**: nativo de AWS, sin estado propio que administrar. Solo sirve para AWS y es más verboso.
2. **AWS CDK**: infraestructura en TypeScript, que genera CloudFormation. Menos conocido fuera del mundo AWS.
3. **Terraform**: lenguaje declarativo (HCL), muy usado en la industria y reutilizable en otras nubes y proveedores. Requiere administrar el estado.

## Decisión
Terraform. Es la herramienta más pedida en ofertas de DevOps/SRE y el HCL se lee bien en un PR.

- Estado remoto en un bucket S3 cifrado, con versionado y bloqueo. Se crea una sola vez con un módulo de arranque (bootstrap).
- Un directorio por ambiente (`staging`, luego `prod`) sobre módulos compartidos.
- CI con `fmt`, `validate` y `plan` en cada PR; `apply` con aprobación manual.

## Consecuencias
- Hay que cuidar el bucket del estado, porque puede contener valores sensibles (ver [ADR 0005](0005-red-sin-nat-y-secretos.md)).
- La licencia de Terraform cambió a BUSL en 2023; OpenTofu es una alternativa compatible si eso llegara a importar. No es un problema para este uso.
