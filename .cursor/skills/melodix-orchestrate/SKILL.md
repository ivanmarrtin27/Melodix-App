---
name: melodix-orchestrate
description: Orquesta una fase de Melodix leyendo memoria, planificando, delegando en explorador/Flutter/Supabase y cerrando con revisión humana. Usar al empezar una fase, repartir trabajo o cuando haya que decidir el siguiente paso del TFG sin implementar de más.
---

# Orquestar Melodix

Chat principal = coordinador. El humano aprueba y revisa.

## Inicio de fase
1. Leer `AGENTS.md` y `MEMORY.md`.
2. Confirmar la vía activa: MVP YouTube oficial (IFrame visible) + Deezer metadatos. El spike nativo, si existe, es prueba técnica con MP3/M4A documentados.
3. Si la petición es vaga, preguntar. No inventar alcance.

## Reparto
- Contexto o “dónde está X”: subagente `melodix-explore` (solo lectura).
- App, UI, Riverpod, go_router, players: `melodix-flutter`.
- Auth, RLS, Edge Functions, timestamp 24 h: `melodix-supabase`.
- No crear agentes extra (qa, docs) en este pack.

## Ritmo
- Una fase cada vez.
- Plan antes de cambios grandes. Spec antes de funciones grandes (RF o pantallas nuevas).
- Cambios pequeños: se puede implementar tras un plan corto.
- Si otro worker edita el player, no pisar `lib/`, `pubspec.yaml`, `android/` ni `ios/`.

## Cierre
1. El humano revisa el diff y prueba en Android lo tocado.
2. Actualizar `MEMORY.md` al cerrar decisión o fase (sin secretos, ~50 líneas).
3. Parar. No encadenar la fase siguiente sin pedirlo.

## Prohibido en cualquier fase
yt-dlp, InnerTube, scraping, extraer audio de YouTube, ocultar el IFrame, truco Meulify/Demus, APIs YT no oficiales. No bloquear YouTube con un anuncio Melodix.
