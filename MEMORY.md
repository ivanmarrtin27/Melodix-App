# MEMORY.md — Melodix

Memoria entre sesiones. Máx. ~50 líneas. Sin secretos. Resumir lo que ya no aporte.

## Estado actual
- Pack Cursor inicial creado (rules, agents, skills, AGENTS.md, MEMORY.md).
- El código Flutter de la app puede estar creándose en paralelo (spike de player nativo).
- MVP aún no cerrado de extremo a extremo.

## Vía activa de producto
- El usuario quiere que se pueda oír la música que se quiera.
- MVP: YouTube Data API solo en servidor + IFrame oficial de YouTube siempre visible.
- Pueden salir anuncios de YouTube. Sin lock screen ni segundo plano para audio de YouTube.
- Melodix no pone un anuncio propio para desbloquear la reproducción de YouTube.
- Deezer: solo metadatos y portadas, sin audio completo.

## Decisiones (y por qué)
- Stack: Flutter 3.x, Riverpod, go_router, Supabase. Android-first. Encaja con el v0.2.
- Reward 24 h del anteproyecto v0.2: desbloquea un tema visual, no música. Quedó documentado así; el alumno lo confundió con el modelo antiguo de “24 h de música”. Se registra como comportamiento v0.2, no como invento.
- Lock screen / gapless nativo: solo MP3/M4A remotos con derechos documentados (propio, licencia, demo, CC).
- Spike just_audio/audio_service con demos royalty-free: prueba técnica permitida o en curso. No reproduce audio de YouTube.
- Humano revisa todo. Una fase cada vez. Plan/spec antes de cambios grandes.

## Prohibido para siempre
- yt-dlp, InnerTube, scraping, extraer audio de YouTube, ocultar el IFrame, truco Meulify/Demus, APIs YT no oficiales.

## Aprendizajes
- Estar en una store no demuestra licencia de catálogo.
- YouTube oficial y lock screen a la vez no son compatibles en el MVP.

## Próximos pasos
- Terminar o revisar el spike nativo sin usarlo para YouTube.
- Scaffold Flutter del MVP cuando toque esa fase, sin pisar el player.
