# F1-T07 — Stack tecnológico y validación

**Project Kirara · Genesis · 0.1 · 26/12/2026**

## Selección
| Tecnología | Uso y elección | Alternativa condicionada |
|---|---|---|
| Blood 0.0.22 (baseline reportada por el titular en Pandora) | motor nativo; elegir build exacta por hash y probar Windows | no sustituir automáticamente: si IPC/toolchain falla, rediseñar frontera o evaluar otra versión con autorización |
| LLVM/Clang + lld-link + MSVC/Windows SDK | compilación nativa de Blood | toolchain oficial compatible con versión fijada |
| Godot 4.8 .NET x64 | render 2D, UI, edición de escenas, cámara, shaders; MIT | Compatibility renderer si GPU no soporta renderer preferido |
| .NET 10 SDK x64, C# | gateway, lifecycle proceso, async HTTP, SQLite (Microsoft.Data.Sqlite) | fijar patch compatible con editor/export templates |
| Godot Shading Language | membranas, partículas y tintes visuales | shaders simples / sprites de bajo coste |
| Krita + Inkscape | diseño de originales raster/vector y export PNG | herramientas equivalentes que preserven fuente y licencias |
| Ollama + qwen3:0.6b | primera IA local; pesos compartidos y respuesta estructurada | proveedor rules siempre disponible, comparar posteriormente modelos pequeños |
| SQLite | persistencia local transaccional | no servidor de base de datos en beta |
| NDJSON + JSON Schema 2020-12 | contrato legible, depurable y acotado | transporte binario solo con medición |
| Blood test/lint, xUnit, Python jsonschema (QA del diseño) | unidad, contrato y fixture; Python no dependencia de ejecución de Kirara | tests equivalentes verificables |
| Git/Git LFS, CI GitHub Actions, VS Code | plan futuro de colaboración, versionado y compilación | no se inicia repositorio en esta entrega |

No se incluye Unity, Unreal, Kubernetes, Redis, Docker, motores de física complejos o IA remota: la combinación propuesta prioriza mundo 2D local y complejidad defensible. El SDK y editor 4.8 deben coincidir con export templates; la edición standard de Godot no incluye C#. Qwen3-0.6B tiene licencia Apache 2.0 en los pesos publicados por Qwen; verificar tag/digest de Ollama, dependencias y licencias del paquete exacto antes de redistribuir. Evitar descarga automática o desactivar antivirus. Modelo gratuito para uso local no implica coste de cómputo cero ni garantía de rendimiento.

## Evidencia y puerta de aceptación
- Documentación oficial Blood describe x86-64 Windows como experimental; 0.x pre-alpha sin estabilidad de compatibilidad. La compilación anterior de Pandora es evidencia de otra aplicación, no prueba de Kirara.
- Documentación estable Godot 4.8 requiere SDK .NET 10 o posterior y edición .NET.
- En este entorno Linux se constató Godot 4.8 standard mediante --version; no están disponibles Blood, dotnet, PowerShell u Ollama en PATH. No prueba Windows ni puente .NET.
- DDL y contratos JSON se ejecutan localmente en validador de fase 1; evidencia independiente en validacion/resultado-local.txt.
- Ejecute el script de preflight en Windows 11 x64. No instala nada ni descarga modelos. Confirma presencia de herramientas, intenta compilar y ejecutar un fixture Blood desechable y comprueba Ollama local, opcionalmente una inferencia corta con formato estructurado.
- Validación decisiva pendiente: en fase 2/3 implementar handshake bidireccional .NET <> Blood, levantar escena Godot .NET, completar 1000 ticks, simular pérdida de Ollama y restaurar checkpoint SQLite. Registrar versiones de binarios, SDK, GPU y resultados; no congelar stack ni declarar compatibilidad antes de esa evidencia.

### Preflight
Desde el directorio extraído:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\validacion\Test-Kirara-Environment.ps1" -GodotExe "C:\ruta\Godot_v4.8-stable_mono_win64.exe"
```
El bypass está limitado a ese proceso: revisar el código antes de ejecutarlo. Si Godot .NET está en PATH puede omitirse el argumento. Añadir -ProbeModel solo si Ollama está instalado, en ejecución y ya tiene el modelo qwen3:0.6b. Un SKIP no significa aprobado. Usar terminal Windows x64. Registrar resultado sin publicar rutas personales ni logs con datos de usuario.

## Fuentes oficiales
- Blood releases: https://github.com/anomalyco/blood/releases
- Blood Windows bootstrap: https://github.com/anomalyco/blood/blob/dev/docs/windows-bootstrap.md
- Godot C#: https://docs.godotengine.org/en/4.8/tutorials/scripting/c_sharp/c_sharp_basics.html
- Godot 2D: https://docs.godotengine.org/en/stable/tutorials/2d/index.html
- Godot licencias: https://godotengine.org/license/
- .NET: https://dotnet.microsoft.com/download/dotnet/10.0
- Ollama: https://docs.ollama.com/capabilities/structured-outputs
- Qwen: https://huggingface.co/Qwen/Qwen3-0.6B
- SQLite: https://sqlite.org/foreignkeys.html
- JSON Schema: https://json-schema.org/draft/2020-12
