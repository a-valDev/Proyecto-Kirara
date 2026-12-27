# Project Kirara
## F1-T01 — Visión, objetivos y alcance

| Campo | Valor |
|---|---|
| Proyecto | Project Kirara |
| Fase | 1 — Genesis |
| Tarea | F1-T01 |
| Versión documental | 0.1 |
| Fecha | 26 de diciembre de 2026 |
| Estado | Propuesta para revisión y aprobación |
| Modalidad | Simulación experimental de vida artificial |
| Plataforma de partida | Windows 11 x64 |

## 1. Visión del producto

Project Kirara será un simulador de universos microscópicos artificiales en el que el usuario podrá definir las condiciones de un ecosistema, crear colonias de organismos digitales y observar su evolución. La inteligencia colectiva (Hive Mind) será el principio de organización central: cada colonia tendrá un cerebro coordinador, memoria colectiva y organismos subordinados con capacidades de ejecución y autonomía local.

Kirara tendrá una presentación interactiva en 2D con arte original, animaciones y efectos de apariencia microscópica. Su objetivo no es simular biología real con precisión científica demostrada ni afirmar que sus agentes tienen conciencia; es proporcionar un entorno experimental para estudiar el comportamiento emergente de sistemas artificiales.

## 2. Problema y propuesta de valor

Crear experimentos de vida artificial suele requerir programar reglas, configurar modelos y herramientas gráficas por separado. Kirara reunirá estos elementos en un entorno local donde el usuario pueda configurar, observar, documentar y comparar sus propios universos sin contratar servicios de IA por petición.

El usuario será un observador e interventor del entorno. Las colonias decidirán cómo responder a sus condiciones, dentro de reglas y recursos definidos por el motor. No se programarán resultados como la victoria de una colonia concreta: se medirá qué estrategias funcionan bajo los parámetros elegidos.

## 3. Objetivo general

Diseñar y construir un simulador interactivo de vida artificial con mente colmena, motor de simulación en Blood, representación gráfica original en Godot e inteligencia estratégica local, que permita experimentar con la supervivencia, coordinación, adaptación y evolución de colonias microscópicas digitales.

## 4. Objetivos específicos

1. Implementar un motor de simulación independiente de la presentación, con ciclos de tiempo y reglas biológicas coherentes.
2. Construir un sistema de colonias coordinadas por mentes colmena independientes, capaces de recibir información y emitir órdenes limitadas al mundo simulado.
3. Modelar la alimentación, energía, movimiento, reproducción, muerte y relaciones entre organismos.
4. Introducir herencia, mutaciones y neuroevolución para estudiar cambios entre generaciones.
5. Diseñar organismos, entornos y animaciones 2D originales con una dirección artística microscópica.
6. Permitir configurar, guardar, restaurar, duplicar y comparar experimentos.
7. Evaluar el rendimiento, la estabilidad, la trazabilidad y la reproducibilidad con pruebas y métricas.
8. Publicar una primera beta local para Windows 11 x64 con documentación, dependencias identificadas y pruebas verificables.

## 5. Alcance de la beta inicial (v0.1.0-beta.1)

### Incluido

- Un universo bidimensional de tamaño configurable en unidades de simulación, con límites y recursos.
- Organismos herbívoros, carnívoros y omnívoros; diferenciación de dieta y roles dentro de cada colonia.
- Mente colmena por colonia: reina lógica, memoria y contexto propios, información parcial del entorno y órdenes validadas.
- Reglas individuales básicas y redes pequeñas en etapas posteriores, sin ejecutar un modelo de lenguaje independiente por célula.
- Alimentación, movimiento, consumo energético, salud, nacimiento, muerte, reproducción y mutaciones básicas.
- Interacciones entre colonias: competencia, cooperación y comunicación mediante señales definidas por la simulación.
- Diseño visual original en 2D: sprites, animaciones, shaders, partículas, zoom y selección de organismos.
- Controles de pausa, velocidad y avance por pasos; configuración de parámetros iniciales e intervención ambiental.
- Estadísticas de población, recursos, generaciones y decisiones, así como un inspector de colonias.
- Guardado y carga local; duplicación de universos con semilla, versión de reglas y registro de decisiones.
- Un modelo local de IA inicialmente, con alternativa basada en reglas cuando el proveedor no esté disponible.
- Distribución beta e instalación en Windows 11 x64, una vez probada en equipos compatibles.

### Fuera de alcance de la primera beta

- Renderización 3D completa o realidad virtual.
- Multijugador, servidores públicos, nube y cuentas obligatorias.
- Entrenamiento de modelos de lenguaje a gran escala en tiempo real.
- Conciencia real, emociones reales o validación científica de la biología artificial.
- Acceso autónomo de los agentes a archivos personales, navegador, terminal o sistemas externos.
- Garantías de miles de organismos en tiempo real antes de realizar mediciones.
- Compatibilidad con macOS, Linux, ARM64 o dispositivos móviles antes de validar sus toolchains.

## 6. Usuarios objetivo y experiencia

**Usuario principal:** persona interesada en simulaciones, vida artificial, experimentación o videojuegos de mundo emergente que pueda utilizar una computadora personal.

Flujo principal:

1. Crear un universo y seleccionar una semilla, recursos, organismos y colonias.
2. Iniciar el ecosistema y observar las colonias mediante una cámara 2D.
3. Inspeccionar el estado de una colonia y las decisiones de su mente colmena.
4. Cambiar parámetros ambientales, pausar o acelerar la simulación.
5. Guardar el experimento, duplicarlo y comparar su evolución con otra configuración.

No se impone un objetivo de victoria ni un final fijo; la experiencia es experimental. Un universo puede prosperar o sufrir extinciones.

## 7. Principios de la mente colmena

- Una colonia es una entidad colectiva con identidad, recursos, miembros, estrategias y memoria.
- La reina lógica planifica en función de informes y señales de sus células, sin acceso omnisciente al estado completo del mundo.
- Una misma instancia de inferencia podrá atender varias colonias, manteniendo sus contextos separados.
- Las células ejecutan órdenes dentro de restricciones físicas y pueden aplicar comportamiento local de supervivencia.
- La IA propone acciones de un catálogo cerrado. Blood verifica identidad, vigencia, recursos y condiciones antes de ejecutarlas.
- Se desacoplan las decisiones estratégicas del ciclo de simulación. Si la inferencia se demora o falla, el ecosistema continúa mediante una política de respaldo.
- Se guardan decisiones aplicadas y entradas relevantes para facilitar la repetición de experimentos. Una nueva inferencia no se considera necesariamente determinista.

## 8. Stack tecnológico propuesto

| Componente | Tecnología | Decisión |
|---|---|---|
| Motor de simulación | Blood | Fuente de verdad del mundo, reglas, genética y estados. Versionado fijo tras validación. |
| Visualización | Godot 4, edición .NET | Escenas y presentación 2D; no duplica las reglas de simulación. |
| Integración | C# / .NET | Adaptador de procesos, comunicación e interfaz gráfica. |
| Efectos | Godot Shading Language | Membranas, iluminación y efectos orgánicos. |
| Arte 2D | Krita e Inkscape | Recursos originales, sprites y elementos vectoriales. |
| IA estratégica | Ollama + Qwen3 0.6B | Primer experimento local. El modelo es intercambiable. |
| Redes individuales | Redes pequeñas y algoritmos de neuroevolución en Blood | Introducción progresiva; sin dependencia obligatoria de LLM por organismo. |
| Comunicación | IPC local, mensajes estructurados y versionados; JSON como punto de partida | Validar en Windows; migrar a representación compacta si las mediciones lo justifican. |
| Persistencia | SQLite y archivos de estado versionados | Memoria por colonia, ejecuciones y checkpoints. |
| Calidad | Blood Test, xUnit, GitHub Actions | Pruebas automáticas y benchmarks reproducibles. |
| Recursos | Git y Git LFS según tamaño | Control de versiones del código y recursos de arte. |

La selección de Godot sustituye el enfoque web anterior (HTML, CSS, TypeScript, PixiJS y WebView2). Se escogerá la versión estable de Godot .NET y del SDK de .NET compatible durante F1-T07. Blood se mantiene como núcleo por preferencia del proyecto, pero su toolchain para Windows es experimental; se validará la comunicación con el cliente antes de aprobar la arquitectura.

## 9. Dirección artística inicial

Estética microscópica orgánica, con entornos oscuros, materia suspendida, organismos translúcidos y bioluminiscencia moderada. Cada organismo tendrá silueta, textura, membrana y animación distinguibles. Los colores podrán indicar colonia o características, sin ser el único medio de diferenciación.

Se prefieren recursos propios o correctamente licenciados. Los elementos biológicos del universo serán de diseño original; no se replicarán personajes, niveles ni recursos de otros videojuegos.

## 10. Metas técnicas iniciales (no resultados medidos)

- Prototipo: un universo con 100 organismos distribuidos en hasta cinco colonias.
- Visualización: objetivo de 60 FPS en un equipo de referencia aún por especificar; medir por separado la frecuencia del motor y el renderizado.
- Motor: reloj fijo y configurable; las decisiones de IA no bloquean el ciclo de simulación.
- Funcionamiento local tras instalar componentes y modelos. El consumo máximo de memoria y tiempos de respuesta se fijarán con datos de las pruebas F1-T07 y F6.
- Reproducción: misma semilla y configuración, más decisiones registradas y versión del motor, para repetir experimentos bajo condiciones controladas.

## 11. Criterios de aceptación de F1-T01

- [x] Visión y propósito del producto documentados.
- [x] Objetivo general y objetivos específicos definidos.
- [x] Usuarios y flujo principal identificados.
- [x] Alcance de primera beta y exclusiones documentados.
- [x] Mente colmena definida como arquitectura principal de inteligencia.
- [x] Dirección visual y propuesta tecnológica actualizadas.
- [ ] Revisión y aprobación del alcance por el titular del proyecto.

Esta tarea no incluye instalar herramientas, implementar el motor ni certificar su rendimiento. El siguiente paso es F1-T02: elaborar los requerimientos funcionales a partir del alcance aprobado.

## Referencias técnicas

- Blood: https://github.com/anomalyco/blood
- Godot, documentación 2D: https://docs.godotengine.org/en/stable/tutorials/2d/index.html
- Godot, C# y .NET: https://docs.godotengine.org/en/stable/tutorials/scripting/c_sharp/c_sharp_basics.html
- Godot, licencia: https://godotengine.org/license/
- Godot, MultiMeshInstance2D: https://docs.godotengine.org/en/stable/classes/class_multimeshinstance2d.html
- Ollama, respuestas estructuradas: https://docs.ollama.com/capabilities/structured-outputs
- Qwen3 0.6B: https://huggingface.co/Qwen/Qwen3-0.6B
