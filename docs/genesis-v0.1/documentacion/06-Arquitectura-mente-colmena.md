# F1-T06 — Arquitectura de mente colmena (Hive Mind)

**Project Kirara · Genesis · 0.1**

## Decisión principal: cerebro compartido, identidades aisladas
La reina es el coordinador lógico de una colonia, no la única célula inteligente. El modelo de lenguaje es un servicio compartido, no un agente omnisciente. Una instancia de inferencia atiende solicitudes de diferentes colmenas, cada una con su propia memoria, contexto y límites. Compartir pesos no equivale a compartir memoria. Las células tienen política local (reglas primero, red neuronal pequeña después). La IA no controla físicamente procesos: propone intenciones dentro de una simulación cerrada.

```mermaid
flowchart TB
    U[Observador] --> G[Godot 2D / UI C#]
    G -->|Comandos NDJSON| B[Blood: motor autoritativo]
    B -->|Snapshots, eventos, solicitudes| G
    B --> A[Colmenas A..E: memoria y reglas]
    A --> C[Organismos y políticas locales]
    C --> A
    G --> Q[Gateway C#: cola de inferencia]
    Q -->|HTTP loopback, JSON| O[Ollama: un modelo local]
    O -->|JSON propuesto| Q
    Q -->|Propuesta con ID y vigencia| B
    B -->|Checkpoint, eventos y decisiones| G
    G --> P[Persistencia SQLite]
    P -->|Checkpoint verificado| G
```

## Límites de responsabilidad
| Componente | Responsabilidad | No hace |
|---|---|---|
| Blood | ciclo, RNG, reglas, entidades, órdenes, percepciones, estado canónico, validación semántica | render, HTTP externo, SQL de UI |
| Godot .NET | ventanas, cámara, animación, inputs, inspector y métricas visuales | biología, resolución de combate, modificación directa de estado |
| C# gateway | proceso hijo, IPC, validación sintáctica, cola IA, HTTP localhost, persistencia y recovery | decidir si una acción biológica se ejecuta |
| Ollama | generar propuesta estructurada sobre observación limitada | herramientas, ejecución de comandos, memoria persistente entre colonias |
| SQLite | ledger de ejecución, snapshots, decisiones y estadísticas indexadas | decidir estado de mundo |

Propuesta de capacidades Blood: Stdio para canal; ningún Fs/Net/Process/Env si IPC puro lo permite. El gateway posee acceso acotado a carpeta de datos de Kirara (selección explícita para exportación). No usar shell; lanzar binario local fijado con argumentos constantes y streams redirigidos. stdout solo protocolo; stderr log procesado en paralelo para evitar bloqueos.

## Estrategia a tres escalas
- **Colectiva:** reina lógica, objetivos, distribución de roles y memoria de colonia. Una propuesta por colonia cada 100 ticks como máximo; ventana de vigencia 100 ticks posteriores a solicitud. Prioridad local siempre prevalece si condición biológica cambia.
- **Táctica:** Blood transforma objetivos en órdenes para miembros elegibles con proximidad/rol. Ejemplo: food -> recolectores exploran una zona conocida; guardias no reciben necesariamente misma orden.
- **Individual:** sensor limitado, acciones, coste, reacción. No necesita solicitar IA para cada movimiento. Esta separación permite que un cerebro coordine 20 o más cuerpos simultáneamente sin ejecutar 20 modelos.

### Observación estratégica
Incluye run ID, colonia, tick de corte, total vivos, energía media, cantidad por rol, alarmas y hasta 16 observaciones locales agregadas (posición, clase de recurso/peligro u otra colonia observada, antigüedad), hasta 8 objetivos previos, hasta 8 resultados de acciones. Sin paths, archivos, credenciales, prompts de otros agentes, historial global ni nombres libremente instructivos. Memoria estructurada con máximo 32 registros (tipo, objetivo, tick, valor/rendimiento; descarte estable por antigüedad y desempate por ID). No conservar cadena de razonamiento.

### Catálogo y validación
La propuesta contiene strategy en {forage, scout, defend, hunt, regroup, cooperate, wait}, goal opcional de clase region/colony/none y coordenadas/ID según tipo; role y budget_units 0..10 determinan máximo de miembros elegibles asignados (no energía); resumen opcional <=160 chars de resultado público, no razonamiento interno. En rules-v1 cooperate solicita alianza solo a colmena conocida, defend habilita patrulla/huida, hunt exige dieta permitida, target conocido y conflicto; una orden no ejecuta un ataque remoto. Una intención wait usa role any y budget 0. Los objetivos se validan según strategy en Blood; el esquema JSON solo restringe estructura.

## Flujo, latencia y fallos
1. Blood genera decision_request con request_id, run, colony, observed_tick, expires_tick, estado observado.
2. C# recibe, valida y encola; máximo una pendiente/en ejecución por colonia y máximo cinco pendientes totales. Round robin por colonia, una inferencia en curso; sin bloqueo del hilo principal.
3. Si no hay proveedor, cola llena, se venció la solicitud o timeout de 15 s de pared, el motor sigue reglas; en cada frontera sin propuesta o con caducidad registra fallback cuando toma una decisión estratégica. No esperar hasta que IA responda para mover organismos.
4. Llamar POST /api/chat local en Ollama con stream=false, format con esquema, think=false si modelo/versión soportan, temperature 0 y límite de salida propuesto 256 tokens. Un contexto por solicitud (lista messages nueva); no utilizar historial global. Limitar observación y prompt a 8 KiB. Respuesta se descarta si se cierra sesión, proveedor se cambia o expiró request.
5. Gateway valida estructura y límite; envía decision_proposal que conserva request_id original y no confía en IDs generados por modelo.
6. Blood valida run, colonia, vigencia, duplicado, rol, recursos, objetivos conocidos y relaciones; aplica una propuesta como máximo una vez, en siguiente frontera válida, registra hash de observación y orden efectiva. Si no es legal, fallback.
7. Guardar decisión efectiva (proveedor model/rules, status applied/rejected/expired, tick, objetivo, razón de validación). Replay usa las decisiones efectivas e intervenciones registradas, no reconsulta el modelo.

### Política de respaldo inicial
Si peligro cercano -> defend; si hambre o energía escasa -> forage para dietas que lo permitan o hunt si hay objetivo conocido; si baja cobertura -> scout; si población dispersa -> regroup; en otro caso wait. Desempate estable y reglas versionadas. La ausencia de IA es estado operativo normal.

### Riesgos y contramedidas
| Riesgo | Control |
|---|---|
| modelo inventa objetivos | catálogo y mapa de conocimiento de colonia |
| fuga entre colmenas | construcción de contexto desde ID autoritativo, pruebas de aislamiento |
| saturación | backpressure, timeout y fallback |
| prompt injection | entradas numéricas/catálogo, sin herramientas; salida validada |
| reinicio del motor | cancelación de solicitudes antiguas; restore y nuevo handshake |
| no determinismo | replay de acciones efectivas, versión fija del motor; no afirmar mismo resultado de inferencia |
| modelo pequeño incompetente | comparar contra rules, sustituir proveedor sin cambiar reglas |
| lenguaje experimental | prueba de contrato Windows, fijar toolchain y decidir go/no-go |
