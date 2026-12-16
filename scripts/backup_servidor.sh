#!/bin/bash
# =====================================================================
# Nom:         backup_servidor.sh
# Descripció:  Fa una còpia de seguretat comprimida (.tar.gz) d'un
#              directori del servidor. El nom del fitxer inclou la data
#              i l'hora: backup_AAAAMMDD_HHMMSS.tar.gz
# Autor:       Tècnic júnior - EverPia Consulting
# Data:        2026-12-16
# Ús:          sudo ./backup_servidor.sh <directori_origen> <directori_desti>
#              Exemple: sudo ./backup_servidor.sh /etc /var/backups
# Codis de retorn:
#   0 -> còpia feta correctament
#   1 -> nombre d'arguments incorrecte
#   2 -> el directori d'origen no existeix
#   3 -> no s'ha pogut crear el directori de destinació
#   4 -> error en crear la còpia
# =====================================================================

# 1. Validem els arguments
if [ $# -ne 2 ]; then
    echo "Ús: ./backup_servidor.sh <directori_origen> <directori_desti>"
    exit 1
fi

directori_origen="$1"
directori_desti="$2"

if [ ! -d "$directori_origen" ]; then
    echo "Error: El directori d'origen $directori_origen no existeix."
    exit 2
fi

# 2. Si el destí no existeix, el creem
if [ ! -d "$directori_desti" ]; then
    echo "El directori de destinació $directori_desti no existeix. Es crea."
    if ! mkdir -p "$directori_desti"; then
        echo "Error: No s'ha pogut crear el directori $directori_desti."
        exit 3
    fi
fi

# 3. Nom del fitxer amb la data i l'hora actuals
data=$(date +%Y%m%d_%H%M%S)
nom_backup="backup_${data}.tar.gz"
ruta_backup="${directori_desti%/}/$nom_backup"

# 4. Creem la còpia comprimida
#    -C canvia al directori pare per no guardar rutes absolutes
directori_pare=$(dirname "$directori_origen")
nom_directori=$(basename "$directori_origen")

echo "Iniciant còpia de $directori_origen ..."
if tar -czf "$ruta_backup" -C "$directori_pare" "$nom_directori"; then
    mida_backup=$(du -h "$ruta_backup" | cut -f1)
    echo "Còpia creada correctament: $ruta_backup ($mida_backup)"
    exit 0
else
    echo "Error: No s'ha pogut crear la còpia de $directori_origen."
    exit 4
fi

