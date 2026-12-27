# Project Kirara — Fase 1: Genesis

**Baseline documental 0.1 · 26 de diciembre de 2026**

Kirara es un laboratorio local de vida artificial con mundo 2D microscópico, mente colmena, motor Blood y presentación Godot. El usuario crea y altera ecosistemas; las colonias sobreviven, cooperan y compiten con decisiones validadas por reglas. Esta entrega contiene diseño y contratos, no una aplicación lista para jugar.

## Tareas
| ID | Entregable | Estado |
|---|---|---|
| F1-T01 | [Visión y alcance](documentacion/01-Vision-y-alcance.md) | Documentado (original preservado) |
| F1-T02 | [42 requerimientos funcionales](documentacion/02-RF.md) | Documentado |
| F1-T03 | [24 requerimientos no funcionales](documentacion/03-RNF.md) | Documentado |
| F1-T04 | [Reglas físicas y biológicas](documentacion/04-Reglas-del-universo.md) | Diseñado |
| F1-T05 | [Organismos, genética y arte](documentacion/05-Organismos-y-arte.md) | Diseñado |
| F1-T06 | [Arquitectura de mente colmena](documentacion/06-Arquitectura-mente-colmena.md) | Diseñado |
| F1-T07 | [Stack y validación Windows](documentacion/07-Stack-y-validacion-Windows.md) | Seleccionado; ejecución Windows pendiente |
| F1-T08 | [Modelo de datos y protocolos](documentacion/08-Modelo-de-datos-y-protocolo.md) | Diseñado; artefactos estáticos verificados |
| F1-T09 | [QA y estrategia de versiones](documentacion/09-QA-y-versionado.md) | Plan documentado; QA de producto pendiente |
| F1-T10 | Repositorio, estructura inicial del código y publicación | Excluido por petición del titular |

## Cómo utilizar el paquete
1. Abrir ZIP y extraer. Leer los documentos por orden o abrirlos en VS Code (Markdown Preview).
2. Revisar alcance y constantes propuestas. Las cifras son decisiones iniciales revisables, no resultados medidos.
3. Consultar los contratos JSON Schema y DDL SQLite ejecutables; la matriz QA está en CSV UTF-8, utilizable con Excel o VS Code.
4. Validar diseño de forma independiente con Python 3 y jsonschema (solo herramienta de QA); no es dependencia de Kirara. Desde carpeta extraída:
   ```powershell
   python -m pip install -r .\validacion\requirements.txt
   python .\validacion\validate_design.py
   ```
5. Ejecutar preflight Windows siguiendo F1-T07. Si falta una herramienta, obtenerla de su sitio oficial. No se instalará software ni creará repositorio automáticamente.
6. Una vez revisados los documentos y superada la validación local, continuar con la tarea de repositorio cuando el titular lo solicite.

## Artefactos adicionales
- datos/schema.sql: DDL SQLite v1 con relaciones, checks y transacciones.
- contratos/: tres JSON Schemas, para mundo, protocolo y respuesta de IA.
- ejemplos/: configuración inicial, propuesta IA y mensajes sintéticos.
- validacion/: matrices RF/RNF/QA, script Python, evidencia de diseño, script PowerShell y fixture Blood desechable.

## Resultados
26 comprobaciones de diseño aprobadas por el validador local: esquemas, ejemplos positivos/negativos, SQLite, rollback, integridad y cobertura. No se certifica la aplicación ni compatibilidad Windows. Blood, .NET, Ollama y PowerShell no disponibles en el entorno de esta entrega; Godot 4.8 standard detectado. El preflight Windows no se ejecutó aquí. La arquitectura .NET <> Blood, arte y aprendizaje deben implementarse en fases siguientes. No se crean ni modifican repositorios Git/GitHub.
