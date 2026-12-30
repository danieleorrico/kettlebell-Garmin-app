#!/bin/bash
# Gira dentro il contenitore con l'SDK Garmin: compila l'app, poi la prova nel simulatore ufficiale.
cd /app/kettlebell
OUT=/app/uscita; mkdir -p $OUT
openssl genrsa -out /tmp/k.pem 4096 2>/dev/null && openssl pkcs8 -topk8 -inform PEM -outform DER -in /tmp/k.pem -out /tmp/k.der -nocrypt
echo "== compilazione"
mkdir -p /tmp/fuori
monkeyc -f monkey.jungle -d fr965 -o /tmp/fuori/kettlebell.prg -y /tmp/k.der -r -l 0 -w 2>&1 | tee $OUT/compilazione.txt
cp /tmp/fuori/kettlebell.prg $OUT/ || { echo "COMPILAZIONE NON RIUSCITA"; exit 1; }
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
N=0
# fotografa solo il quadrante
foto() { N=$((N+1)); import -window root -crop 464x464+108+252 +repage "$S/$(printf %02d $N)-$1.png" 2>/dev/null; }
monkeyc -f monkey.jungle -d fr965 -o /tmp/app.prg -y /tmp/k.der -l 0
timeout 400 monkeydo /tmp/app.prg fr965 > $OUT/esecuzione.txt 2>&1 &
sleep 12
W=$(xdotool search --name "CIQ Simulator" | head -1); xdotool windowfocus $W; sleep 1
t() { for k in "$@"; do xdotool key $k; sleep 1.2; done; }
I=Return; B=Escape; D=Down; U=Up
# il primo tasto serve solo a dare il fuoco alla finestra
xdotool key $I; sleep 2; foto apertura
t $I; foto principale
t $I; foto routine
t $I; foto scheda
t $I; sleep 3; foto pronti
sleep 9; foto amrap
t $I; sleep 1; foto goblet
t $I; sleep 1; foto rematore
t $I; sleep 1; foto spinta
t $D; foto dati
t $U $B; foto pausa
t $D $D $D $I $U $U; foto peso
t $I; foto pausa-peso
t $B; sleep 1; foto ripreso
t $B $D $D $D $D; foto menu-termina
t $I; foto fine
t $I; foto salvato
sleep 3; foto scheda-dopo
t $D $I; foto formati
t $D $D $I; foto tabata-scheda
t $U $I; sleep 13; foto tabata
sleep 18; foto tabata-pausa
t $B $D $D $D $D $I; foto elimina
t $D $I; foto dopo-elimina
t $B; foto elenco
t $B; foto principale
t $D $D $I; foto esercizi
t $D $D $D $D $D $D $I; sleep 1; foto esercizio
t $D; sleep 1; foto esercizio-dopo
t $I; foto peso-esercizio
t $B $B $B; foto principale-2
t $D $D $D $D $I; foto storico
t $I; foto storico-voce
t $B $B $U $I; foto routine-2
t $U $U $U $I; foto scelta
t $D $I $D $D $I; foto scelta-fatta
t $U $U $U $U; foto scelta-fondo
t $I; sleep 1; foto mia
t $D $D $D $D $I; foto mia-elenco
echo "messaggi del simulatore:"; cat $OUT/esecuzione.txt; ls $S | wc -l
