---
name: melodix-scaffold
description: Crea el esqueleto Flutter 3.x de Melodix (Riverpod, go_router, carpetas por feature) cuando el proyecto aún no existe o falta la base. Usar al arrancar el repo de la app o al pedir estructura inicial, sin pisar un reproductor u otro código ya en curso.
---

# Scaffold Melodix

## Antes
1. Leer `MEMORY.md` y comprobar el árbol real.
2. Si ya existen `pubspec.yaml`, `lib/`, `android/` o el player nativo, **no** regenerar el proyecto ni sobrescribir esos archivos. Completar solo lo que falte y esté pedido.
3. Si no hay plan de esta fase, proponerlo y esperar.

## Si el proyecto Flutter no existe
- Crear la app Flutter 3.x orientada a Android, nombre `melodix`.
- No borrar `README.md` ni `assets/logo.png`.
- Añadir dependencias mínimas justificadas: `flutter_riverpod`, `go_router`. Supabase y players solo cuando la fase los necesite.
- Estructura:
  - `lib/main.dart`, `lib/app.dart`
  - `lib/features/auth|search|player|playlists|profile/`
  - `lib/core/` (router, theme, config sin secretos)
- `ProviderScope` en el arranque. Rutas vacías o placeholders en español, sin lógica falsa de YouTube.
- No meter claves. No añadir yt-dlp ni clientes no oficiales.

## Si el proyecto ya existe
- No ejecutar `flutter create` encima.
- No tocar implementación del reproductor.
- Alinear solo estructura faltante acordada en el plan.

## Cierre
- Decir qué se creó y qué se respetó.
- El humano revisa. Actualizar `MEMORY.md` solo si esta fase queda cerrada.
