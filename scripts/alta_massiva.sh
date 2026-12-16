#!/bin/bash
# =====================================================================
# Nom:         alta_massiva.sh
# Descripció:  Dona d'alta usuaris de forma massiva a partir d'un
#              fitxer de text amb el format nom_usuari:contrasenya
#              (un usuari per línia).
# Autor:       Tècnic júnior - EverPia Consulting
# Data:        2026-12-16
# Ús:          sudo ./alta_massiva.sh <fitxer_usuaris>
# Codis de retorn:
#   0 -> fitxer processat
#   1 -> no s'executa com a root
#   2 -> no s'ha indicat el fitxer
#   3 -> el fitxer no existeix
# =====================================================================

# 1. Comprovem privilegis de root
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# Comprovem que s'ha indicat el fitxer
if [ $# -ne 1 ]; then
    echo "Ús: ./alta_massiva.sh <fitxer_usuaris>"
    exit 2
fi

fitxer_usuaris="$1"

# Comprovem que el fitxer existeix
if [ ! -f "$fitxer_usuaris" ]; then
    echo "Error: El fitxer $fitxer_usuaris no existeix."
    exit 3
fi

total_linies=0
usuaris_creats=0
usuaris_existents=0
linies_erronies=0

# 2. Funció que comprova i crea un usuari
#    $1 -> nom d'usuari   $2 -> contrasenya
processar_usuari() {
    local nom_usuari="$1"
    local contrasenya="$2"

    if [ -z "$nom_usuari" ] || [ -z "$contrasenya" ]; then
        echo "[ERROR] Línia amb format incorrecte (cal nom_usuari:contrasenya)."
        linies_erronies=$((linies_erronies + 1))
        return 1
    fi

    if id "$nom_usuari" &>/dev/null; then
        echo "[AVÍS] L'usuari $nom_usuari ja existeix al sistema."
        usuaris_existents=$((usuaris_existents + 1))
        return 0
    fi

    if useradd -m -s /bin/bash "$nom_usuari" && echo "$nom_usuari:$contrasenya" | chpasswd; then
        echo "[OK] Usuari $nom_usuari creat correctament."
        usuaris_creats=$((usuaris_creats + 1))
    else
        echo "[ERROR] No s'ha pogut crear l'usuari $nom_usuari."
        linies_erronies=$((linies_erronies + 1))
        return 1
    fi
}

# 3. Llegim el fitxer línia per línia separant els camps per ':'
#    (la condició || [ -n ... ] processa també l'última línia encara
#    que no acabi en salt de línia)
while IFS=':' read -r nom_usuari contrasenya || [ -n "$nom_usuari" ]; do
    # Saltem les línies buides
    [ -z "$nom_usuari" ] && continue
    total_linies=$((total_linies + 1))
    processar_usuari "$nom_usuari" "$contrasenya"
done < "$fitxer_usuaris"

# 4. Resum final
echo "-----------------------------------------"
echo "Resum de l'alta massiva"
echo "Total de línies processades: $total_linies"
echo "Usuaris creats:              $usuaris_creats"
echo "Usuaris ja existents:        $usuaris_existents"
echo "Línies amb errors:           $linies_erronies"
echo "-----------------------------------------"
exit 0

