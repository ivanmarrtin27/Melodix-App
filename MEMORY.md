# MEMORY.md — Melodix

Memoria entre sesiones. Máx. ~50 líneas. Sin secretos. Resumir lo que ya no aporte.

## Estado actual
- Pack Cursor inicial creado (rules, agents, skills, AGENTS.md, MEMORY.md).
- Spike de player nativo presente en `lib/features/player/` (just_audio/audio_service + demos SoundHelix). No se usa para YouTube.
- Fase UI iniciada: login/registro y shell de pestañas. Auth mock en memoria. Sin Supabase todavía.
- Login mock demo: usuario `admin` y contraseña `admin` (cuenta sembrada en memoria al arrancar; no se persiste).
- Pulido de motion: splash de marca, transiciones auth/pestañas y microinteracciones. MVP aún no cerrado de extremo a extremo.
- Botones «Iniciar sesión / Continuar con Google» en login y registro: solo visuales. No hay OAuth ni Google Sign-In. El toque muestra que aún no está disponible.
- Marca: logo verde (nota-M) en `assets/branding/melodix_logo.png`. Tema oscuro con acento menta/esmeralda. Login y registro: fondo animado de degradado verde (~12 s); estático si hay movimiento reducido.
- Iconos de plataforma: Android `ic_launcher`, iOS AppIcon/LaunchImage y Windows `app_icon.ico` usan el logo verde sobre fondo `#050805`. README sigue con `assets/logo.png`.

## Vía activa de producto
- El usuario quiere que se pueda oír la música que se quiera.
- MVP: YouTube Data API solo en servidor + IFrame oficial de YouTube siempre visible.
- Pueden salir anuncios de YouTube. Sin lock screen ni segundo plano para audio de YouTube.
- Melodix no pone un anuncio propio para desbloquear la reproducción de YouTube.
- Deezer: solo metadatos y portadas, sin audio completo.

## Decisiones (y por qué)
- Stack: Flutter 3.x, Riverpod, go_router, Supabase. Android-first. Encaja con el v0.2.
- Reward 24 h del anteproyecto v0.2: desbloquea un tema visual, no música.
- Lock screen / gapless nativo: solo MP3/M4A remotos con derechos documentados (propio, licencia, demo, CC).
- Arranque: splash breve (~1,5 s) → sin sesión, login/registro; con sesión mock → pestañas Inicio/Buscar/Biblioteca/Perfil (solo título y subtítulo).
- Motion: fade/slide ~220–300 ms, `easeOutCubic`; se acorta si el sistema pide menos animación.
- Auth de esta fase es local/mock. No hay claves ni proyecto Supabase en el cliente.
- El acceso demo `admin` / `admin` es público y solo vale para esta sesión mock en memoria.
- Google en auth es un placeholder de UI (sin dependencia `google_sign_in`). No autentica.
- El player nativo se conserva; el home ya no es PlayerScreen.
- Humano revisa todo. Una fase cada vez.

## Prohibido para siempre
- yt-dlp, InnerTube, scraping, extraer audio de YouTube, ocultar el IFrame, truco Meulify/Demus, APIs YT no oficiales.

## Aprendizajes
- Estar en una store no demuestra licencia de catálogo.
- YouTube oficial y lock screen a la vez no son compatibles en el MVP.

## Próximos pasos
- Revisar esta rebanada de UI y las animaciones en Android.
- Sustituir el auth mock por Supabase cuando toque esa fase, sin meter secretos en Dart.
- Completar Home/búsqueda/biblioteca y el IFrame de YouTube en fases posteriores.
