#!/bin/bash

set -euo pipefail

# ============================================================
# DEDUPLICADOR DE ARCHIVOS
#
# Uso:
#   ./dedup.sh /ruta/a/revisar
#
# Simulación (por defecto):
#   ./dedup.sh /ruta/a/revisar
#
# Borrar duplicados:
#   ./dedup.sh /ruta/a/revisar --delete
#
# Considera duplicado:
#   archivo.ext
#   archivo (1).ext
#   archivo (2).ext
#
# Se comprueba:
#   1. Mismo nombre base
#   2. Mismo tamaño
#   3. Mismo SHA256
# ============================================================

DELETE=false

# ============================================================
# ARGUMENTOS
# ============================================================

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo
    echo "Uso:"
    echo "  $0 <ruta> [--delete]"
    echo
    echo "Ejemplo:"
    echo "  $0 /srv/data-hdd/opencloud/data/storage/users/users/.../viajes"
    echo
    echo "Por defecto solo muestra los duplicados."
    echo "Para borrarlos:"
    echo "  $0 /ruta --delete"
    echo
    exit 1
fi

ROOT="$1"

if [ "${2:-}" = "--delete" ]; then
    DELETE=true
elif [ $# -eq 2 ]; then
    echo "ERROR: argumento desconocido: $2"
    exit 1
fi

# ============================================================
# COMPROBACIONES
# ============================================================

if [ ! -d "$ROOT" ]; then
    echo "ERROR: La ruta no existe:"
    echo "$ROOT"
    exit 1
fi

echo
echo "============================================================"
echo "              DEDUPLICADOR DE ARCHIVOS"
echo "============================================================"
echo
echo "Ruta:"
echo "$ROOT"
echo

if [ "$DELETE" = true ]; then
    echo "MODO: BORRADO"
else
    echo "MODO: SIMULACIÓN"
fi

echo
echo "Buscando archivos..."
echo

# ============================================================
# PROCESAMIENTO
# ============================================================

find "$ROOT" -type f -print0 |
while IFS= read -r -d '' FILE; do

    DIR=$(dirname "$FILE")
    NAME=$(basename "$FILE")

    # Solo consideramos archivos terminados en:
    # " (1)", " (2)", " (3)", etc.
    if [[ "$NAME" =~ ^(.*)\ \([0-9]+\)(\.[^.]*)$ ]]; then

        BASE_NAME="${BASH_REMATCH[1]}${BASH_REMATCH[2]}"
        ORIGINAL="$DIR/$BASE_NAME"

        # El archivo original debe existir
        if [ ! -f "$ORIGINAL" ]; then
            continue
        fi

        SIZE_DUP=$(stat -c%s "$FILE")
        SIZE_ORIGINAL=$(stat -c%s "$ORIGINAL")

        # Si pesan diferente, no son duplicados
        if [ "$SIZE_DUP" -ne "$SIZE_ORIGINAL" ]; then
            continue
        fi

        HASH_DUP=$(sha256sum "$FILE" | awk '{print $1}')
        HASH_ORIGINAL=$(sha256sum "$ORIGINAL" | awk '{print $1}')

        # Hash diferente = archivos diferentes
        if [ "$HASH_DUP" != "$HASH_ORIGINAL" ]; then
            continue
        fi

        echo "DUPLICADO ENCONTRADO"
        echo "  Original : $ORIGINAL"
        echo "  Duplicado: $FILE"
        echo "  Tamaño   : $SIZE_DUP bytes"
        echo "  SHA256   : $HASH_DUP"
        echo

        if [ "$DELETE" = true ]; then
            rm -- "$FILE"
            echo "  -> BORRADO"
            echo
        else
            echo "  -> NO BORRADO (simulación)"
            echo
        fi

    fi

done

echo
echo "============================================================"
echo "                    PROCESO FINALIZADO"
echo "============================================================"
echo
