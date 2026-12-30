# Kettlebell per Forerunner 965

Versione 1.3.0 del 30/12/2026. Compilata con l'SDK Garmin 9.3.0 e provata nel simulatore ufficiale del Forerunner 965. **Le animazioni 1.3.0 non sono ancora state provate sull'orologio.**

## Installazione

1. Scarica `kettlebell.prg` dal ramo [compilata](../../tree/compilata): apri il file e premi "Download raw file".
2. Collega l'orologio via USB al computer e copia il file in `GARMIN/APPS`. Il Mac non mostra l'orologio nel Finder: chiudi Garmin Express e usa OpenMTP.
3. Scollega. L'app "Kettlebell" è nell'elenco delle attività.

Per togliere l'app basta cancellare il file da `GARMIN/APPS`.

## Compilazione

A ogni modifica del ramo `main` GitHub ricompila l'app, la prova nel simulatore Garmin e aggiorna il ramo `compilata`, con le schermate e gli esiti. Usa l'immagine [matco/connectiq-tester](https://github.com/matco/connectiq-tester), mantenuta dalla comunità. Con l'SDK Garmin installato sul Mac si può anche usare `./compila.sh`.

## Tasti durante l'allenamento

| Tasto | Cosa fa |
|---|---|
| START | serie fatta, si passa oltre. In Serie salta anche il recupero. In Tabata e Intervalli mette in pausa |
| SU / GIÙ | alterna animazione e dati |
| BACK o SU tenuto premuto | pausa: riprendi, annulla ultima serie, salta, cambia peso, termina, elimina |

Il tocco sullo schermo è ignorato: con la kettlebell appoggiata al polso partirebbe da solo. Si attiva da Impostazioni > Tocco come START.

## Formati

| Formato | Come funziona | Si regola |
|---|---|---|
| AMRAP | più giri possibile nel tempo | 1-60 min |
| EMOM | un esercizio a intervallo; START quando hai finito, poi riposi fino al successivo | 4-60 min, ogni 30-180 s |
| Tabata | 20 s lavoro, 10 s pausa | giri, lavoro, pausa |
| Intervalli | 40 s lavoro, 20 s pausa | giri, lavoro, pausa |
| Per tempo | finisci i giri prima che puoi | giri |
| Serie | tutte le serie di un esercizio, poi il successivo | serie, recupero |

- Nell'EMOM, se non premi START, a fine intervallo le ripetizioni contano come fatte.
- In Tabata e Intervalli non si contano ripetizioni e chili. Per gli esercizi a un braccio l'orologio vibra a metà: cambia lato.
- AMRAP e Per tempo mostrano a fine allenamento il risultato della volta scorsa.

## Routine pronte

| Routine | Formato | Esercizi |
|---|---|---|
| Corpo intero | AMRAP 15 min | swing 15, goblet squat 12, rematore 10+10, spinta sopra la testa 8+8 |
| Spalle e braccia | Serie 3x, 60 s | spinta 8+8, rematore 12+12, distensioni 12+12, curl 10+10 |
| Gambe e glutei | Serie 3x, 60 s | goblet squat 15, stacco a una gamba 10+10, affondi 16, sumo squat 15 |
| Core | Intervalli 40/20, 3 giri | russian twist, sit-up, windmill, alzate delle gambe |
| Motore | EMOM 12 min | swing 20, goblet squat 12, swing a un braccio 8+8 |
| Tabata swing | Tabata, 4 giri | swing, goblet squat |
| Potenza | EMOM 10 min | strappo 6+6, swing con presa e squat 8 |
| Sfida 100 swing | Per tempo, 5 giri | swing 20, affondi 10 |
| Tecnica di base | Serie 2x, 45 s | stacco 10, squat 10, swing 10, spinta 5+5, camminata 20+20 passi |
| Tutti i 23 | Intervalli 30/15 | uno per ogni esercizio, 17 min |

Ogni routine si può cambiare (formato, durata, ripetizioni, esercizi) e l'app se lo ricorda; "Ripristina" torna all'originale. Ci sono anche tre routine tue: spunta gli esercizi nell'ordine in cui vuoi farli.

## Peso

- **Peso kettlebell**: vale per tutto, parte da 8 kg, da 1 a 60.
- **Peso di un esercizio**: da Ripetizioni e pesi, dalla scheda dell'esercizio o in pausa. Resta salvato e vale in tutte le routine.

## Esercizi

Sono i 23 che il profilo FIT ufficiale di Garmin chiama "kettlebell". Garmin non permette alle app di usare le sue animazioni: queste sono disegnate da zero.

| Nell'app | Nome Garmin |
|---|---|
| Swing a due mani | Kettlebell Swing |
| Swing a un braccio | Single Arm Kettlebell Swing |
| Swing sopra la testa | Kettlebell Swing Overhead |
| Swing, presa e squat | Kettlebell Swing with Flip to Squat |
| Stacco | Kettlebell Deadlift |
| Stacco sumo | Kettlebell Sumo Deadlift |
| Stacco a una gamba | Kettlebell Single Leg Deadlift |
| Da terra a mensola | Kettlebell Floor to Shelf |
| Goblet squat | Kettlebell Goblet Squat |
| Squat | Kettlebell Squat |
| Sumo squat | Kettlebell Sumo Squat |
| Affondi alternati | Alternating Kettlebell Lunge |
| Rematore | Kettlebell Row |
| Spinta sopra la testa | Kettlebell Overhead Press |
| Distensioni a terra | Kettlebell Chest Press |
| Croci a terra | Kettlebell Flye |
| Curl bicipiti | Kettlebell Biceps Curl |
| Strappo a un braccio | Single Arm Kettlebell Snatch |
| Windmill | Kettlebell Windmill |
| Russian twist | Kettlebell Russian Twist |
| Sit-up | Kettlebell Sit-up |
| Alzate delle gambe | Kettlebell Leg Raises |
| Camminata overhead | Kettlebell Overhead Carry |

## Cosa finisce su Garmin Connect

- L'attività con frequenza cardiaca e calorie: Forza per il formato Serie, HIIT per tutti gli altri. Un giro per ogni serie e per ogni recupero.
- Esercizio, ripetizioni, peso e volume sono scritti nel file come campi aggiuntivi. Garmin Connect di norma li mostra solo per le app dello store, quindi potresti non vederli. Sull'orologio restano in Storico (ultimi 30).
- Le app non possono compilare la tabella delle serie di Garmin né segnare i muscoli allenati.
- "Annulla ultima serie" corregge i totali, non il giro già scritto nel file.

## Animazioni

Sono fotogrammi ricavati da un corpo umano 3D (modello MakeHuman, pubblico dominio), non disegni. Come si rifanno è spiegato in [strumenti/animazioni](strumenti/animazioni/LEGGIMI.md).

## Modifiche

- 1.3.0 (30/12/2026): animazioni rifatte da zero con un corpo umano 3D, circa 15 fotogrammi al secondo. Il disegno a segmenti delle versioni precedenti è stato tolto: braccia e gambe sembravano lancette.
- 1.2.0 (30/12/2026): animazioni rifatte per tutti i 23 esercizi. Braccia e gambe con articolazioni naturali, kettlebell nella posizione giusta in ogni fase, croci viste dall'alto, movimento senza scatti tra una fase e l'altra. Schermo più leggero: le scritte si ridisegnano solo quando cambiano e il ritmo dei fotogrammi si adatta all'orologio. In Impostazioni c'è "Fluidità", con i millisecondi per fotogramma.
- 1.1.0 (30/12/2026): prima versione compilata; caratteri più grandi, riepilogo più arioso.
- 1.0.0 (30/12/2026): prima stesura, non compilata.
