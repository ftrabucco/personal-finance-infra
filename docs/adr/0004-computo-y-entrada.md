# 0004. Cómputo Lambda y entrada con API Gateway

- Estado: Aceptado como punto de partida, a revisar tras el spike de la base
- Fecha: 2026-12-03

## Contexto
El tráfico es bajo (3 usuarios, pocas veces al día). Tener un servidor prendido todo el día no se justifica, y se quiere mostrar una arquitectura serverless.

## Opciones consideradas
1. **Lambda con Express adaptado + API Gateway (HTTP API)**.
2. **Lambda con URL de la función**, sin API Gateway. Más simple, pero sin límite de peticiones ni dominio propio.
3. **Fargate** (contenedor siempre prendido) en subred pública con la base privada. Sin arranque en frío y con casi ningún cambio de código, pero con costo fijo.
4. **VPS en AWS** (EC2 o Lightsail): mismo diseño, sin ventaja de aprendizaje.
5. **Lambda sin VPC + Aurora Data API**: evita VPC y NAT, pero obliga a cambiar la capa de datos (Sequelize no usa la Data API directamente, a verificar) y las consultas frecuentes impiden la pausa.

## Decisión
Opción 1. La HTTP API da límite de peticiones (throttling), dominio propio y CORS administrado, y se ve más profesional que exponer la URL de la función. Además se fija un tope de concurrencia reservada en la Lambda como freno de costos.

## Consecuencias
- Cambios al código: adaptador para Lambda, pool de 1 conexión, migraciones en el pipeline y no al arrancar, y manejo de la zona horaria (Lambda corre en UTC).
- Se mide el arranque en frío de Express + Sequelize. Si resulta molesto, se reemplaza por Fargate (opción 3) con un nuevo ADR.
- El costo de API Gateway debería ser de centavos a este volumen. Sin verificar; se confirma en la calculadora.
