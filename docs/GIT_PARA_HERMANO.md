# 🪝 Git para armar niveles (versión corta)

¡Hola, constructor de niveles! Tú y tu hermano trabajan en el mismo juego al
mismo tiempo. Git es como un **cuaderno compartido con "guardar partida"**.
Sigue estos 3 pasos y nunca se pisan el trabajo.

## Tu zona 🧱 (puedes tocar todo esto)
- `res://tests/sandbox_muros_agarres.tscn` → tu campo de pruebas
- `res://levels/` → tus niveles (menos los `.gd`)
- Arrastra estas piezas desde `res://levels/shared/`:
  - `solid_block.tscn` → suelo, muros, repisas (cambia **Size** en el Inspector)
  - `grapple_point.tscn` → agarres (cambia **Kind**: peldaño, fierro, orificio)

## Zona de tu hermano 🔧 (mejor no tocar)
- `core/`, `entities/player/`, `resources/`, `project.godot`, y cualquier `.gd`
- ¿Algo se mueve raro? ¡Avísale en vez de cambiarlo!

## Cada vez que juegas a construir

1. **Antes de empezar → bajar lo nuevo** ⬇️
   En GitHub Desktop: botón **Fetch origin** y luego **Pull origin**.
2. **Construye en Godot** 🎮 y guarda con `Ctrl + S`. Prueba con `F6`.
3. **Guardar partida → commit** 💾
   Escribe qué hiciste, corto y claro: `Nivel: muro alto con 3 peldaños`.
   Marca solo tus archivos (los de tu zona).
4. **Subirlo → push** ⬆️ Botón **Push origin**.

## Trucos
- Un commit = una idea. Mejor 3 commits pequeños que 1 gigante.
- Si sale **"conflict"**, no borres nada: llama a tu hermano. 🙂
- La carpeta `.godot/` nunca se sube (ya está ignorada).
