# F1-T09 — Estrategia de QA, rendimiento y versiones

**Project Kirara · Genesis · 0.1**

## Matriz trazable
validacion/matriz-QA.csv contiene 66 casos base: 42 funcionales y 24 no funcionales. Cada fila mapea un requisito y su aceptación a un tipo de prueba. Todos se mantienen PENDIENTE_IMPLEMENTACION; los resultados de validación de diseño no cambian este estado.

| Nivel | Herramienta | Escenario |
|---|---|---|
| Unidad | blood test | metabolismo, límite, dieta, reproducción, resolución y RNG |
| Generativa | harness Blood con semillas fijas | 10 000 ticks por semilla 0, 1, 42, 999, u64 max; invariantes por tick |
| Integración | xUnit + proceso Blood | handshake, request/ack, mensajes malformados, posiciones y snapshots |
| Integración IA | xUnit fake provider y Ollama optativo | timeout, caída, respuesta inválida, mezcla colonia, expiración y cola |
| Persistencia | xUnit + SQLite temporal | commit/rollback, hash, migración, restore, fork y corrupción |
| Manual/automatizada | Godot headless + Windows real | cámara, 2D, selección, UI, accesibilidad, cierre |
| Rendimiento | Stopwatch, métricas Blood y Godot profiler | 10 min a 100 células/5 colmenas, 10Hz, 1x; 30 min memoria |
| Reproducibilidad | SHA-256 canónico | 1000 ticks con mismo log -> mismo hash; observar primera divergencia |
| Seguridad | fuzzer de protocolo y salida modelo | entradas gigantes, caracteres inválidos, rutas/instrucciones, IDs ajenos |
| Distribución | Windows limpio x64 | instalación, launch, offline, recuperación, licencias y hashes |

### Casos adicionales críticos
- QA-X01 dos células compiten por un recurso de 10 unidades: total extraído <=10.
- QA-X02 colonia extinta no emite órdenes; reina muerta produce sucesión estable.
- QA-X03 dos respuestas del mismo request: una sola puede aplicarse.
- QA-X04 modelo devuelve JSON válido pero objetivo no observado: rechazo semántico.
- QA-X05 pausa y respuesta IA tardía: no avanzar tick; solo aplicar en frontera vigente.
- QA-X06 reiniciar durante guardado: conservar último checkpoint íntegro.
- QA-X07 segmento faltante, fuera de orden o hash incorrecto: no aplicar restore.
- QA-X08 replay incluye intervenciones, fallback, sucesión; sin proveedor IA.
- QA-X09 abrir con versión de protocolo futura: error claro sin modificación.
- QA-X10 carga de 100 organismos, 4x velocidad: si el motor no alcanza objetivo, mostrar velocidad efectiva; sin omitir ticks.

Fixtures pequeños deterministas antes de grandes; proveedor fake antes de Ollama. Datos sintéticos exclusivamente, sin documentos personales. Registrar versión motor/compiler, semilla, configuración, duración, modelo/digest, CPU/RAM/GPU/driver, build release/debug, FPS y tick p50/p95/p99, RAM pico por proceso, profundidad de cola, latencia y ratio fallback. Separar mediciones IA y simulación. Sin afirmar soporte de un equipo por benchmarks en otro.

## Control de cambios (plan, no repositorio)
Usar SemVer del producto 0.1.0-alpha.1 durante prototipo; objetivo v0.1.0-beta.1 en fase 7. Versionar independiente protocol=1, save_format=1, rules=rules-v1, rng=pcg32-v1 y schema SQLite user_version=1. La versión Blood y commit/hash se registran con compilación, y el modelo con tag/digest. Cambios de reglas incompatibles crean rules-v2; los replays previos requieren versión original o migración explícita. Mantener changelog y decisiones ADR cuando exista el repo. Git LFS para recursos grandes si es necesario; no versionar bases locales, checkpoints, modelos, archivos de escenas temporales, credenciales ni binarios de terceros sin autorización. CI futuro en Windows x64: comprobar formato, blood check/test/lint/build, dotnet test/build, schema tests y artefactos de prueba. No se configura ni crea GitHub Actions ahora.

## Criterios de avance
- F1: documentación de nueve tareas, contratos y DDL coherentes, validación estática reproducible; aprobación del usuario y validación de toolchain aún pendientes.
- F2: motor puro, ticks y pruebas de reglas, IPC básico. No empezar gran arte antes de confirmar comunicación.
- F3: integración Godot .NET y mundo visual con assets originales; prueba de ida y vuelta en Windows.
- F4: IA colmena, fallback, herencia, red individual y comparación con baseline.
- F5: save/load/fork/replay, dashboards y experimentos.
- F6: QA completa, rendimiento, privacidad, accesibilidad y corrección de bloqueantes.
- F7: instalador/export release, licencias, documentación para usuarios, beta distribuible.
 
Puerta beta: todos requisitos M y casos críticos aprobados, S fallidos documentados y aprobados como recorte; sin pérdida de datos, escapes del catálogo, fallos de aislamiento, crashes reproducibles críticos ni incompatibilidad del equipo objetivo. Fase no completada operativamente hasta pruebas reales. No se crean repositorio, ramas, commits, remoto ni publicación en esta entrega.
