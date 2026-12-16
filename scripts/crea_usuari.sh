#!/bin/bash
# =====================================================================
# Nom:         crea_usuari.sh
# Descripció:  Crea un usuari del sistema amb directori personal,
#              shell /bin/bash i la contrasenya indicada.
# Autor:       Tècnic júnior - EverPia Consulting
# Data:        2026-12-16
# Ús:          sudo ./crea_usuari.sh <usuari> <contrasenya>
# Codis de retorn:
#   0 -> usuari creat correctament
#   1 -> no s'executa com a root
#   2 -> nombre d'arguments incorrecte
#   3 -> l'usuari ja existeix
#   4 -> error en crear l'usuari o assignar la contrasenya
# =====================================================================

# 1. Comprovem que s'executa com a root
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# 2. Comprovem que hi ha exactament 2 arguments
if [ $# -ne 2 ]; then
    echo "Ús: ./crea_usuari.sh <usuari> <contrasenya>"
    exit 2
fi

nom_usuari="$1"
contrasenya="$2"

# 3 i 4. Comprovem si l'usuari ja existeix
if id "$nom_usuari" &>/dev/null; then
    echo "L'usuari $nom_usuari ja existeix al sistema."
    exit 3
fi

# 5. Creem l'usuari i li assignem la contrasenya
if ! useradd -m -s /bin/bash "$nom_usuari"; then
    echo "Error: No s'ha pogut crear l'usuari $nom_usuari."
    exit 4
fi

if ! echo "$nom_usuari:$contrasenya" | chpasswd; then
    echo "Error: No s'ha pogut assignar la contrasenya a $nom_usuari."
    exit 4
fi

echo "Usuari $nom_usuari creat correctament."
exit 0

