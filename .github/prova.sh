#!/bin/bash
# Gira dentro il contenitore con l'SDK Garmin: compila, poi prova nel simulatore ufficiale.
APP=gara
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
# Copia con una gara finta accelerata, per vedere le schermate in corsa
rm -rf /tmp/finta; cp -r /app/gara /tmp/finta; cd /tmp/finta; rm source/Prove.mc
sed -i 's/mCalc.update(t, d, info.currentHeartRate);/Finta.passo(mCalc);/; s/private var mRunning = false;/private var mRunning = true;/' source/GaraField.mc
cat > source/Finta.mc <<'M'
import Toybox.Lang;
module Finta {
    var t = 0;
    var d = 0.0f;
    function passo(c) {
        // rallenta vicino al gel, per vedere l'avviso
        var passi = (c.gelIn != null && c.gelIn <= 90) || (c.gelIn != null && c.gelIn > 2660) ? 8 : 90;
        for (var i = 0; i < passi; i++) {
            t += 1;
            d += t < 5000 ? 3.42f : 3.30f;
            c.update(t, d, t < 3000 ? 160 : 168);
        }
    }
}
M
cd /app/gara; monkeyc -f monkey.jungle -d fr965 -o /tmp/vera.prg -y /tmp/k.der -l 0
timeout 60 monkeydo /tmp/vera.prg fr965 > $OUT/esecuzione.txt 2>&1 &
sleep 12; fuoco; foto prima-del-via
c() { xdotool mousemove $1 $2; sleep 0.4; xdotool click 1; sleep 1; }
# sfondo nero, come sul 965 durante la corsa, e avviso a tutto schermo attivo
c 236 12; c 280 62; c 437 87; c 236 12; c 262 87; foto nero
# impostazioni sull'orologio: Settings > Trigger App Settings
c 72 12; xdotool key Up; sleep 0.4; xdotool key Up; sleep 0.5; c 132 990; sleep 1; xdotool mousemove 340 484; foto impostazioni
t $D $I; foto obiettivo
t $U $U $I; foto obiettivo-minuti
t $B; foto annullato
t $D $I; foto tetto
t $U $U $U $I; foto tetto-cambiato
t $U $U $I; foto mezza
t $D $I; foto obiettivo-mezza
t $B $U $I $B; foto tornata-maratona
cd /tmp/finta; monkeyc -f monkey.jungle -d fr965 -o /tmp/finta.prg -y /tmp/k.der -l 0
timeout 200 monkeydo /tmp/finta.prg fr965 >> $OUT/esecuzione.txt 2>&1 &
sleep 10; for i in $(seq 1 62); do foto corsa; sleep 1.7; done
# chiude l'avviso: sotto la gara deve essere andata avanti
c 236 12; c 262 112; foto dopo-avviso; sleep 4; foto dopo-avviso
echo "messaggi del simulatore:"; cat $OUT/esecuzione.txt
! grep -q "^Error" $OUT/esecuzione.txt || { echo "ERRORE DURANTE L'ESECUZIONE"; exit 1; }
