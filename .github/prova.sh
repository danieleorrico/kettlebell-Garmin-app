#!/bin/bash
# Gira dentro il contenitore con l'SDK Garmin: compila, poi prova nel simulatore ufficiale.
APP=mattina
cd /app/$APP
OUT=/app/uscita; mkdir -p $OUT/schermate /tmp/fuori; S=$OUT/schermate
openssl genrsa -out /tmp/k.pem 4096 2>/dev/null && openssl pkcs8 -topk8 -inform PEM -outform DER -in /tmp/k.pem -out /tmp/k.der -nocrypt
echo "== compilazione"
monkeyc -f monkey.jungle -d fr965 -o /tmp/fuori/$APP.prg -y /tmp/k.der -r -l 0 -w 2>&1 | tee $OUT/compilazione.txt
cp /tmp/fuori/$APP.prg $OUT/ || { echo "COMPILAZIONE NON RIUSCITA"; exit 1; }
ls -l $OUT/$APP.prg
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
N=0
foto() { N=$((N+1)); import -window root -crop 464x464+108+252 +repage "$S/$(printf %02d $N)-$1.png" 2>/dev/null; }
intera() { N=$((N+1)); import -window root "$S/$(printf %02d $N)-$1.png" 2>/dev/null; }
t() { for k in "$@"; do xdotool key $k; sleep 1.2; done; }
fuoco() { xdotool windowfocus $(xdotool search --name "CIQ Simulator" | head -1); xdotool mousemove 340 484; sleep 1; }
I=Return; B=Escape; D=Down; U=Up
monkeyc -f monkey.jungle -d fr965 -o /tmp/vera.prg -y /tmp/k.der -l 0
timeout 300 monkeydo /tmp/vera.prg fr965 > $OUT/esecuzione.txt 2>&1 &
sleep 12; fuoco; foto apertura
xdotool key $I; sleep 2; foto primo-tasto
t $I; foto open-book
t $I $I; foto halo
t $I $I; foto scapolari
t $I; foto recupero
t $I; foto spinta
t $D $D; foto spinta-corretta
t $B; foto pausa
t $D $D $I; foto scartata
t $D $D $I; foto mobilita
t $B $D $D $I
# scheda elastici fino in fondo, saltando i recuperi
t $D $I; for i in $(seq 1 60); do xdotool key $I; sleep 0.35; [ $((i % 6)) = 0 ] && foto elastici; done
echo "messaggi del simulatore:"; cat $OUT/esecuzione.txt
! grep -q "^Error" $OUT/esecuzione.txt || { echo "ERRORE DURANTE L'ESECUZIONE"; exit 1; }
