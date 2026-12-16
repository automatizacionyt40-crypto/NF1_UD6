#!/bin/bash
# =====================================================================
# Nom:         check_space.sh
# Descripció:  Rep la ruta d'un directori, valida que existeixi i
#              mostra l'espai que ocupa (du -sh).
# Autor:       Tècnic júnior - EverPia Consulting
# Data:        2026-12-16
# Ús:          ./check_space.sh <directori>
# Codis de retorn:
#   0 -> correcte
#   1 -> no s'ha indicat cap directori
#   2 -> el directori indicat no existeix
# =====================================================================

# 1. Comprovem que s'ha passat un argument
if [ $# -eq 0 ]; then
    echo "Error: Cal indicar un directori."
    exit 1
fi

directori="$1"

# 2. Comprovem que l'argument és un directori existent
if [ ! -d "$directori" ]; then
    echo "Error: El directori indicat no existeix."
    exit 2
fi

# 3. Calculem l'espai ocupat (primer camp de la sortida de du -sh)
espai=$(du -sh "$directori" 2>/dev/null | cut -f1)

echo "L'espai ocupat pel directori $directori és de $espai bytes."
exit 0

