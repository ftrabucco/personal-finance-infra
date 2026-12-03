# 0005. Red sin NAT, cotización del dólar y secretos

- Estado: Aceptado
- Fecha: 2026-12-03

## Contexto
La Lambda de la API debe estar en la VPC para llegar a la base privada, y desde ahí no tiene salida a internet. Un NAT Gateway cuesta unos 36 USD/mes antes del tráfico (0,045 USD/hora más 0,005 USD/hora por IPv4, según la página de precios de VPC de AWS, ejemplo de US East Ohio). Es más que todo el VPS actual.

La API consulta una cotización pública del dólar todos los días (DolarAPI como fuente principal y BCRA de respaldo).

## Opciones consideradas
1. **NAT Gateway**: simple, pero demasiado caro para este proyecto.
2. **Lambda de cotización fuera de la VPC**: las funciones sin VPC tienen internet sin costo extra. Consulta la API y le pasa el dato a la Lambda de la API con una llamada de Invoke por la red de AWS.
3. **IPv6 saliente** con un egress-only internet gateway, sin costo por hora. Requiere que el servicio externo responda por IPv6, sin verificar.
4. **Carga manual** de la cotización por el usuario, que ya existe como endpoint. Queda de respaldo.

## Decisión
Opción 2, con la opción 4 como respaldo. No hay NAT en el diseño.

## Secretos
Una Lambda dentro de una VPC sin NAT no llega a SSM Parameter Store ni a Secrets Manager, porque son APIs públicas de AWS, salvo con un endpoint de VPC, que se cobra por hora. Por eso los secretos van como **variables de entorno** de la función (cifradas en reposo), cargadas por Terraform desde variables de CI.

## Consecuencias
- Los valores secretos pueden quedar en el estado de Terraform: el bucket va cifrado, con acceso restringido y sin acceso público.
- Rotar un secreto implica un nuevo despliegue.
- Si algún día se justifica un NAT o un endpoint, este ADR se reemplaza.
