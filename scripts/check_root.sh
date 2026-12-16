#!/bin/bash
# =====================================================================
# Nom:         check_root.sh
# Descripció:  Comprova si l'script s'executa amb privilegis de
#              superusuari (root, UID = 0). Si és així mostra l'usuari
#              actual i el directori de treball.
# Autor:       Tècnic júnior - EverPia Consulting
# Data:        2026-12-16
# Ús:          ./check_root.sh   (o bé: sudo ./check_root.sh)
# Codis de retorn:
#   0 -> s'executa com a root
#   1 -> no s'executa com a root
# =====================================================================

# Comprovem l'UID de l'usuari que executa l'script
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

usuari_actual=$(whoami)

echo "Usuari actual: $usuari_actual"
echo "Directori de treball: $PWD"
exit 0

