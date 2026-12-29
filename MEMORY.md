# MEMORY.md — Melodix

Memoria entre sesiones. Máx. ~50 líneas. Sin secretos. Resumir lo que ya no aporte.

## Estado actual
- Pack Cursor inicial creado (rules, agents, skills, AGENTS.md, MEMORY.md).
- Spike de player nativo en `lib/features/player/` (just_audio/audio_service + demos SoundHelix). No se usa para YouTube.
- UI: login/registro y shell de pestañas. Auth mock en memoria. Cliente Supabase inicializado (URL + clave publicable).
- Login mock demo: usuario `admin` y contraseña `admin` (cuenta sembrada en memoria; no se persiste).
- Shell: títulos grandes vía `ScreenHeader`; cambio de pestaña con deslizamiento lateral de 450 ms.
- Buscar: categorías en reposo; al enviar llama a la Edge Function `youtube-search`. Resultados: portada cuadrada, nombre del tema y artista. Sin resultados ficticios.
- Reproducción MVP: ruta `/watch/:videoId` con IFrame oficial de YouTube siempre visible; título y canal debajo. Atrás vuelve a Buscar.
- `youtube-search` v5: sonda con «daft punk» → HTTP 200 y 15 resultados. El secreto `YOUTUBE_API_KEY` se actualizó en Supabase. Google Cloud «My First Project»: YouTube Data API v3 habilitada; clave con restricción de API YouTube Data API v3 y aplicación Ninguno.
- Botones Google en login/registro: atajo de desarrollo que abre la sesión mock `admin`. Sin OAuth.
- Perfil: avatar con inicial; nombre local opcional; aviso de sesión mock. El perfil aún no usa Auth de Supabase.

## Vía activa de producto
- MVP: YouTube Data API solo en servidor + IFrame oficial de YouTube siempre visible.
- Pueden salir anuncios de YouTube. Sin lock screen ni segundo plano para audio de YouTube.
- Melodix no pone un anuncio propio para desbloquear la reproducción de YouTube.
- Deezer: solo metadatos y portadas, sin audio completo.

## Decisiones (y por qué)
- Stack: Flutter 3.x, Riverpod, go_router, Supabase. Android-first.
- Reward 24 h del anteproyecto v0.2: desbloquea un tema visual, no música.
- Lock screen / gapless nativo: solo MP3/M4A remotos con derechos documentados.
- Auth de esta fase sigue siendo local/mock. La clave publicable de Supabase sí está en el cliente; la de YouTube no.
- Búsqueda: POST `youtube-search` con `{ q, maxResults: 15 }`. Tests usan un doble; no pegan red.
- Player nativo intacto. El audio de YouTube nunca se envía a just_audio.
- Humano revisa todo. Una fase cada vez.

## Prohibido para siempre
- yt-dlp, InnerTube, scraping, extraer audio de YouTube, ocultar el IFrame, truco Meulify/Demus, APIs YT no oficiales.

## Aprendizajes
- YouTube oficial y lock screen a la vez no son compatibles en el MVP.
- Un 503 de la Edge Function hay que mostrarlo tal cual; no rellenar con un catálogo local.
- Una clave de YouTube válida en Google Cloud no basta: el secreto de Supabase tiene que ser esa misma clave. Restricción de aplicación Android o referrer bloquearía a la Edge Function.

## Próximos pasos
- Probar en Android: buscar un tema real, ver resultados y abrir el IFrame visible.
- Sustituir el auth mock por Supabase cuando toque esa fase.
