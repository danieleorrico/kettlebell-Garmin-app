# Mattina, forza e mobilità guidate (Forerunner 965)

Versione 1.0.0 del 23/12/2026, compilata il 30/12/2026. Compilata con l'SDK Garmin 9.3.0 e provata nel simulatore ufficiale del Forerunner 965. **Non ancora provata sull'orologio vero.**

Tre schede: **Forza kettlebell** e **Forza elastici** (circa 30 minuti l'una), **Mobilità** (circa 15). Registra l'attività con la frequenza cardiaca.

## Installazione

1. Scarica `mattina.prg` dal ramo [mattina-compilata](../../tree/mattina-compilata): apri il file e premi "Download raw file".
2. Collega l'orologio via USB al computer e copia il file in `GARMIN/APPS`. Il Mac non mostra l'orologio nel Finder: chiudi Garmin Express e usa OpenMTP.
3. Scollega l'orologio.

## Tasti

| Tasto | Cosa fa |
|---|---|
| START o tocco | serie fatta; nel recupero passa subito alla serie dopo |
| SU / GIÙ | corregge le ripetizioni fatte; nel recupero aggiunge o toglie 15 s |
| BACK | pausa: riprendi, salva e chiudi, scarta |

Per spinta sopra la testa, rematore e flessioni l'app ricorda le ripetizioni della volta prima.

## Cambiare le schede

Si modifica solo `mattina/source/Schede.mc`.

## Compilazione

A ogni modifica di questo ramo GitHub ricompila, prova nel simulatore Garmin e aggiorna il ramo `mattina-compilata`, con schermate ed esiti. Usa l'immagine [matco/connectiq-tester](https://github.com/matco/connectiq-tester), mantenuta dalla comunità.

