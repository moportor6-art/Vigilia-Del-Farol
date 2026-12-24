# Servidor de salas (jugar a dos por código)

Solo junta a dos personas por un código de cinco letras y pasa sus mensajes. No guarda datos.

1. En render.com: **New → Blueprint**, elige este repositorio y acepta. Usa el `render.yaml` de la raíz (plan gratis).
2. Copia la dirección que te da, por ejemplo `https://vigilia-salas.onrender.com`.
3. Escribe en `actualizador/servidor.txt` esa dirección empezando por `wss://`: `wss://vigilia-salas.onrender.com`.

El juego lee ese archivo al arrancar: no hace falta publicar otra versión. El plan gratis se duerme si nadie juega y tarda hasta un minuto en despertar.
