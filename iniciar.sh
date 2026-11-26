#!/bin/bash
# Lanzador de Madera Labrada Lodge — PDF Brochure
# Inicia un servidor HTTP local y abre el navegador

PUERTO=8765
DIR="$(cd "$(dirname "$0")" && pwd)"

# Liberar puerto si está en uso
fuser -k ${PUERTO}/tcp 2>/dev/null

# Iniciar servidor Python en background
cd "$DIR"
python3 -m http.server ${PUERTO} --bind 127.0.0.1 > /dev/null 2>&1 &
SERVER_PID=$!

echo "Servidor iniciado (PID $SERVER_PID) en http://localhost:${PUERTO}"
sleep 0.8

# Abrir en el navegador predeterminado
xdg-open "http://localhost:${PUERTO}/index.html"

echo "Cierra esta terminal cuando termines de usar el brochure."
echo "(El servidor se detiene al cerrar la terminal)"

# Mantener servidor vivo mientras la terminal esté abierta
wait $SERVER_PID
