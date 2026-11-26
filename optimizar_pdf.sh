#!/bin/bash
# Optimizador PDF para WhatsApp — Madera Labrada Lodge
# Rasteriza páginas con Ghostscript → empaqueta con img2pdf

INPUT="$1"

if [ -z "$INPUT" ]; then
  # Buscar el PDF más reciente en Desktop, Downloads y la carpeta del script
  INPUT="$(ls -t \
    ~/Desktop/*.pdf \
    ~/Downloads/*.pdf \
    "$(dirname "$0")"/*.pdf \
    2>/dev/null | grep -v '_wa\|_hd' | head -1)"
fi

if [ -z "$INPUT" ] || [ ! -f "$INPUT" ]; then
  echo "ERROR: No se encontró PDF."
  echo "Uso: bash optimizar_pdf.sh mi_brochure.pdf"
  exit 1
fi

DIR="$(dirname "$INPUT")"
BASE="$(basename "$INPUT" .pdf)"
OUT_WA="$DIR/${BASE}_wa.pdf"
OUT_HD="$DIR/${BASE}_hd.pdf"
TMPDIR=$(mktemp -d)

echo "Fuente: $INPUT"
echo ""

# ── VERSION WHATSAPP ─────────────────────────────────────────────
# Paso 1: Ghostscript renderiza cada página a JPEG 96 DPI
echo "[1/3] Renderizando páginas a JPEG 96 DPI..."
gs -dNOPAUSE -dBATCH -dQUIET \
   -sDEVICE=jpeg \
   -r96 \
   -dJPEGQ=82 \
   -sOutputFile="$TMPDIR/pag_%03d.jpg" \
   "$INPUT"

PAGES=($(ls "$TMPDIR"/pag_*.jpg 2>/dev/null | sort))
NPAGES=${#PAGES[@]}

if [ "$NPAGES" -eq 0 ]; then
  echo "ERROR: Ghostscript no generó imágenes."
  rm -rf "$TMPDIR"; exit 1
fi
echo "   → $NPAGES páginas generadas"

# Paso 2: img2pdf empaqueta los JPEGs en PDF A4 sin re-codificar
echo "[2/3] Empaquetando con img2pdf..."
python3 -m img2pdf "${PAGES[@]}" \
  --pagesize A4 \
  --fit shrink \
  -o "$OUT_WA" 2>/dev/null

rm -rf "$TMPDIR"

SIZE_WA=$(du -sh "$OUT_WA" 2>/dev/null | cut -f1)
echo "   → $OUT_WA ($SIZE_WA)"

# ── VERSION HD ───────────────────────────────────────────────────
echo "[3/3] Generando versión HD (150 DPI para imprimir / email)..."
gs -dNOPAUSE -dBATCH -dQUIET \
   -sDEVICE=pdfwrite \
   -dCompatibilityLevel=1.4 \
   -dPDFSETTINGS=/ebook \
   -sOutputFile="$OUT_HD" \
   "$INPUT"

SIZE_HD=$(du -sh "$OUT_HD" 2>/dev/null | cut -f1)
echo "   → $OUT_HD ($SIZE_HD)"

echo ""
echo "✓ Listo."
echo "  WhatsApp:     $OUT_WA  ($SIZE_WA)"
echo "  Alta calidad: $OUT_HD  ($SIZE_HD)"
xdg-open "$DIR" 2>/dev/null
