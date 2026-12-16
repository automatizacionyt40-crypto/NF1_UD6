#!/bin/bash
# =====================================================================
# Nom:         manteniment_sistema.sh
# Descripció:  Manteniment automàtic del servidor:
#              - Esborra els fitxers de /tmp amb més de 7 dies.
#              - Controla l'ús de la partició arrel (/) i avisa si
#                supera el 80%.
#              Tota la informació s'afegeix (>>) al fitxer de registre
#              /var/log/manteniment_sox.log amb data i hora a cada línia.
#              Preparat per executar-se des del crontab de root.
# Autor:       Tècnic júnior - EverPia Consulting
# Data:        2026-12-16
# Ús:          sudo ./manteniment_sistema.sh
# Codis de retorn:
#   0 -> manteniment fet
#   1 -> no s'executa com a root
# =====================================================================

fitxer_log="/var/log/manteniment_sox.log"
llindar_alerta=80

# Cal ser root per escriure a /var/log i esborrar fitxers de /tmp
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Aquest script requereix privilegis de superusuari."
    exit 1
fi

# Escriu una línia al log amb el format: AAAA-MM-DD HH:MM:SS missatge
registrar() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1" >> "$fitxer_log"
}

registrar "[INFO] ===== Inici del manteniment del sistema ====="

# 1. Neteja de fitxers temporals de més de 7 dies
#    -print mostra cada fitxer abans d'esborrar-lo per deixar-ne constància
fitxers_esborrats=0
while read -r fitxer; do
    [ -z "$fitxer" ] && continue
    registrar "[INFO] Esborrat: $fitxer"
    fitxers_esborrats=$((fitxers_esborrats + 1))
done < <(find /tmp -type f -mtime +7 -print -delete 2>&1)
registrar "[INFO] Neteja de /tmp completada. Fitxers esborrats: $fitxers_esborrats"

# 2. Control d'espai a la partició arrel
us_disc=$(df / --output=pcent | tail -n 1 | tr -dc '0-9')
registrar "[INFO] Ús actual de la partició arrel (/): ${us_disc}%"

if [ "$us_disc" -gt "$llindar_alerta" ]; then
    registrar "[ALERTA] Espai en disc ocupat per sobre del 80% (Ús actual: ${us_disc}%)"
fi

registrar "[INFO] ===== Fi del manteniment del sistema ====="
exit 0

# ---------------------------------------------------------------------
# Planificació (crontab de root -> sudo crontab -e):
# Executar cada diumenge a les 02:00 hores:
# 0 2 * * 0 /usr/local/sbin/manteniment_sistema.sh
# ---------------------------------------------------------------------

