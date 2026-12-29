# youtube-search

Proxy de búsqueda de Melodix hacia YouTube Data API v3. El contrato es el de producción: POST JSON `{ q, maxResults? }` y respuesta `{ results, query }`.

- La clave vive solo en el secreto de Supabase `YOUTUBE_API_KEY`. No va en Dart, assets, git ni este README.
- En Google Cloud hay que habilitar **YouTube Data API v3** en el mismo proyecto que emitió esa clave.
- Una clave de servidor **no** puede restringirse solo a apps Android: la llama la Edge Function, no el teléfono. Restringe la clave a la API de YouTube Data v3.
- No pegues la clave en chats ni la copies al cliente.
