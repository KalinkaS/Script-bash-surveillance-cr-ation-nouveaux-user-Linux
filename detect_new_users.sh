#!/bin/bash


WHITELIST="/opt/security/user_whitelist.txt"
CURRENT="/tmp/current_users_$(date +%F).txt"
ALERT_USERS="/tmp/alert_users_$(date +%F).txt"

mkdir -p /var/log/seclog
LOGFILE="/var/log/seclog/user_monitoring.log"

# Extraction des users UID ≥ 1000 
getent passwd | awk -F: '$3 >= 1000 {print $1}' > "$CURRENT"

# Comparaison whitelist
grep -Fxv -f "$WHITELIST" "$CURRENT" > "$ALERT_USERS"

# Si suspect
if [[ -s "$ALERT_USERS" ]]; then
    echo "[ALERTE - $(date)] Nouveaux comptes détectés : $(cat "$ALERT_USERS" | tr '\n' ', ')" | tee -a "$LOGFILE"
    mail -s "[Sécurité - Campus Sciences U Lyon] Création de comptes non autorisés" e.legal@sciences-u.fr < "$ALERT_USERS"
else
    echo "[INFO - $(date)] Aucune création de compte non autorisée détectée." >> "$LOGFILE"
fi

# clear
rm -f "$CURRENT" "$ALERT_USERS"
