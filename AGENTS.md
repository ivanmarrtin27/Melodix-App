# AGENTS.md — Melodix

TFG DAM de Iván Martín Molina (2026/27): app Android de música para oír temas vía YouTube oficial.

## Stack y estructura
- Flutter 3.x + Dart, Riverpod, go_router, Supabase. Android primero.
- Features en `lib/features/`. El repo puede estar aún sin código de app.

## Comandos
- `flutter pub get` · `flutter run` · `flutter test` · `flutter analyze`

## Convenciones
- UI, docs y comentarios en español. Identificadores en inglés.
- El humano revisa todo el output de IA.

## Memoria
- Al empezar una fase, lee `MEMORY.md`.
- Al cerrar una decisión o fase, actualiza `MEMORY.md` (máx. ~50 líneas, sin secretos).

## Forma de trabajar
- Una fase cada vez. Plan antes de cambios grandes. Spec antes de funciones grandes.
- Mentalidad de revisor. No inventes alcance.

## Límites
- ✅ Siempre: IFrame YouTube visible; API de YouTube solo en servidor; Deezer solo metadatos/portadas.
- ⚠ Pregunta antes: dependencias nuevas, cambios de esquema, iOS.
- 🚫 Nunca: yt-dlp, InnerTube, scraping, extraer u ocultar audio/IFrame de YouTube, truco Meulify/Demus, APIs YT no oficiales. No pises el player si otro proceso lo está editando.

## Verificación
- `flutter analyze` / `flutter test` si existe el proyecto. Probar en Android el flujo tocado.
