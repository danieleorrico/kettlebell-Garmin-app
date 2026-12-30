#!/bin/bash
# Gira dentro il contenitore con l'SDK Garmin: compila l'app, poi la prova nel simulatore ufficiale.
cd /app/kettlebell
OUT=/app/uscita; mkdir -p $OUT
openssl genrsa -out /tmp/k.pem 4096 2>/dev/null && openssl pkcs8 -topk8 -inform PEM -outform DER -in /tmp/k.pem -out /tmp/k.der -nocrypt
echo "== compilazione"
monkeyc -v
monkeyc -f monkey.jungle -d fr965 -o $OUT/kettlebell.prg -y /tmp/k.der -r -l 0 -w 2>&1 | tee $OUT/compilazione.txt
[ -f $OUT/kettlebell.prg ] || { echo "COMPILAZIONE NON RIUSCITA"; exit 1; }
ls -l $OUT/kettlebell.prg
echo "== controllo dei tipi (solo informativo)"
monkeyc -f monkey.jungle -d fr965 -o /tmp/tipi.prg -y /tmp/k.der -l 1 > $OUT/tipi.txt 2>&1; tail -40 $OUT/tipi.txt
echo "== prove nel simulatore"
monkeyc -f monkey.jungle -d fr965 -o /tmp/prove.prg -y /tmp/k.der -t -l 0 || exit 1
export DISPLAY=:1
Xvfb :1 -screen 0 1280x1024x24 > /dev/null 2>&1 &
simulator > /dev/null 2>&1 &
sleep 8
timeout 240 monkeydo /tmp/prove.prg fr965 -t > $OUT/prove.txt 2>&1
cat $OUT/prove.txt
grep -q "^PASSED" $OUT/prove.txt || { echo "PROVE NON SUPERATE"; exit 1; }
echo "== schermate dal simulatore"
apt-get -qq update > /dev/null 2>&1; apt-get -qq -y install xdotool imagemagick > /dev/null 2>&1
S=$OUT/schermate; mkdir -p $S
foto() { import -window root $S/$1.png 2>/dev/null; }
monkeyc -f monkey.jungle -d fr965 -o /tmp/app.prg -y /tmp/k.der -l 0
timeout 200 monkeydo /tmp/app.prg fr965 > $OUT/esecuzione.txt 2>&1 &
sleep 12; foto 01
xdotool search --name "" getwindowname %@ 2>/dev/null | sort | uniq -c | head
W=$(xdotool search --name "Connect IQ" | head -1); [ -n "$W" ] && xdotool getwindowgeometry $W
tasto() { xdotool windowfocus $W 2>/dev/null; xdotool key --window $W $1 2>/dev/null; xdotool key $1; sleep 2; }
tasto Return; foto 02
tasto Return; foto 03
tasto Return; foto 04
tasto Return; foto 05
sleep 9; foto 06
cat $OUT/esecuzione.txt
