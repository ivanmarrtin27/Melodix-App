---
name: melodix-ui-from-captures
description: Construye pantallas Flutter de Melodix a partir de capturas o del listado UX del anteproyecto, con textos en español y el IFrame de YouTube visible cuando hay reproducción. Usar al maquetar Home, búsqueda, reproductor u otras pantallas desde imágenes, Figma o la sección 5 del v0.2.
---

# UI desde capturas (Melodix)

## Entrada
- Capturas, Figma o la tabla de pantallas del anteproyecto v0.2.
- Si falta una captura, usar la tabla: Splash, Registro, Login, Recompensa 24 h, Home, Resultados, Reproductor, Playlists, Perfil.
- No inventar un diseño genérico si hay captura: copiar jerarquía, no el catálogo ilegal.

## Pasos
1. Leer `MEMORY.md`. Confirmar si la pantalla es MVP YouTube o el spike nativo.
2. Listar elementos visibles y RFs que cubre (RF01–RF07).
3. Implementar en Flutter, textos en español, identificadores en inglés.
4. Home: buscador, descubrimiento, playlists recientes, mini player si aplica.
5. Reproductor YouTube: el IFrame oficial debe verse. No taparlo con portada a pantalla completa ni fingir lock screen.
6. Reproductor nativo: solo si la fuente es MP3/M4A documentada.
7. Recompensa 24 h: vídeo simulado y tema visual. No es un peaje para oír música.
8. Verificar en viewport Android. El humano compara con la captura.

## Límites
- Deezer: portadas/metadatos, no audio.
- No copiar UI de Meulify/Demus para justificar un player oculto.
- No pisar archivos del player si otro worker los está editando.
