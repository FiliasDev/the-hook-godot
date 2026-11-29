# 🪝 Git para armar niveles (versión corta)

¡Hola, Santi, constructor de niveles! Tú y tu hermano trabajan en el mismo juego
al mismo tiempo. Git es como un **cuaderno compartido con "guardar partida"**.
Sigue estos pasos y nunca se pisan el trabajo.

## Tu zona 🧱 (puedes tocar todo esto)
- `res://tests/sandbox_muros_agarres.tscn` → muros, paredes y ganchos
- `res://tests/sandbox_caida.tscn` → torres para probar el daño por caída
- `res://levels/` → tus niveles (menos los `.gd`)
- Arrastra estas piezas desde `res://levels/shared/`:
  - `solid_block.tscn` → suelo, muros, techos. Cambia **Size** en el Inspector.
    Marca **Is Metal** y el gancho ya no se clava ahí (se ve con rayas).
  - `corner_anchor.tscn` → gancho de **esquina de arriba** de un muro.
    Ponlo justo en la esquina. **Wall Side** = hacia qué lado está el muro.
    Las líneas blancas te muestran dónde cuelga Lizy y adónde trepa.

> En cualquier pared normal el gancho se clava solo y Lizy sale disparada.
> La cuerda para subir y bajar solo existe en los ganchos de esquina.

## Zona de tu hermano 🔧 (mejor no tocar)
- `core/`, `entities/player/`, `resources/`, `project.godot`, y cualquier `.gd`
- ¿Algo se mueve raro? ¡Avísale en vez de cambiarlo!

## Cada vez que juegas a construir

1. **Antes de empezar → bajar lo nuevo** ⬇️
   En GitHub Desktop: **Fetch origin** y luego **Pull origin**.
2. **Construye en Godot** 🎮 y guarda con `Ctrl + S`. Prueba la escena con `F6`.
3. **Guardar partida → commit** 💾
   Escribe qué hiciste, corto y claro: `Nivel: paredes paralelas con gancho arriba`.
   Marca solo tus archivos (los de tu zona).
4. **Subirlo → push** ⬆️ Botón **Push origin**.

## Trucos
- Un commit = una idea. Mejor 3 commits pequeños que 1 gigante.
- Los archivos que terminan en **`.uid`** sí se suben siempre. Son el "DNI"
  de cada archivo para Godot: si faltan, las escenas se rompen.
- Si sale **"conflict"**, no borres nada: llama a tu hermano. 🙂
- La carpeta `.godot/` nunca se sube (ya está ignorada).
