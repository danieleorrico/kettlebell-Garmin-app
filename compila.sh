#!/bin/bash
# Compila l'app Kettlebell per il Forerunner 965. Uso: ./compila.sh
set -e
cd "$(dirname "$0")"
CFG="$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg"
[ -f "$CFG" ] || CFG="$HOME/.Garmin/ConnectIQ/current-sdk.cfg"
[ -f "$CFG" ] || { echo "SDK non trovato: apri Connect IQ SDK Manager e scarica l'ultimo SDK e il dispositivo Forerunner 965."; exit 1; }
SDK="$(cat "$CFG")"
MC="${SDK%/}/bin/monkeyc"
[ -x "$MC" ] || { echo "Compilatore non trovato in $MC"; exit 1; }
KEY="$HOME/.garmin_developer_key.der"
if [ ! -f "$KEY" ]; then
  T="$(mktemp)"
  openssl genrsa -out "$T" 4096
  openssl pkcs8 -topk8 -inform PEM -outform DER -in "$T" -out "$KEY" -nocrypt
  rm "$T"; chmod 600 "$KEY"
  echo "Creata la chiave sviluppatore: $KEY (da conservare)"
fi
mkdir -p pronte
if "$MC" -f kettlebell/monkey.jungle -d fr965 -o pronte/kettlebell.prg -y "$KEY" -r -l 0 > pronte/esito.txt 2>&1; then
  echo "Fatto. Copia pronte/kettlebell.prg nella cartella GARMIN/APPS dell'orologio."
else
  cat pronte/esito.txt
  echo "Compilazione non riuscita: incolla a Claude il testo qui sopra (è anche in pronte/esito.txt)."
  exit 1
fi
