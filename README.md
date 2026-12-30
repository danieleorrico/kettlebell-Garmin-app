# Gara, campo dati per maratona e mezza (Forerunner 965)

Versione 1.1.1 del 30/12/2026. Compilata con l'SDK Garmin 9.3.0 e provata nel simulatore ufficiale del Forerunner 965. **Non ancora provata sull'orologio vero.**

Mostra frequenza cardiaca con tetto per tratto, arrivo previsto, distacco dall'obiettivo e conto alla rovescia del gel.

## Installazione

1. Scarica `gara.prg` dal ramo [gara-compilata](../../tree/gara-compilata): apri il file e premi "Download raw file".
2. Collega l'orologio via USB al computer e copia il file in `GARMIN/APPS`. Il Mac non mostra l'orologio nel Finder: chiudi Garmin Express e usa OpenMTP.
3. Scollega l'orologio.

## Come si aggiunge

È un campo dati, non un'app: non compare tra le attività.

1. Corsa > tieni premuto SU > impostazioni della Corsa > Schermate dati: crea una pagina con **un solo campo** e scegli Connect IQ > Gara.
2. Per il riquadro del gel a tutto schermo attiva anche l'avviso Connect IQ tra gli avvisi della Corsa. La vibrazione e la scritta "GEL ORA" ci sono comunque.

## Impostazioni dall'orologio

Prima di partire: apri Corsa, tieni premuto SU, entra in **Campi Connect IQ > Gara**. La voce compare solo dopo aver aggiunto il campo a una schermata.

- "Tipo di gara" passa da maratona a mezza con START. Obiettivo e tetti sono **separati** per i due tipi.
- Nelle altre voci SU e GIÙ cambiano il valore, START conferma, BACK annulla.
- Prima del via la schermata mostra tipo di gara e obiettivo, per controllare di avere il profilo giusto.

Valori di partenza, da adattare:

| Voce | Maratona | Mezza |
|---|---|---|
| Obiettivo | 3:30:00 | 1:46:00 |
| Tetto FC 1 | 162 fino al km 10 | nessuno (fino al km 5) |
| Tetto FC 2 | 165 fino al km 30 | nessuno (fino al km 15) |
| Tetto FC 3 | nessuno | nessuno |

In comune: gel da 45 g ogni 45 minuti, margine GPS 6 per mille.

- La FC confrontata col tetto è la media degli ultimi 10 s. Vibra dopo 20 s sopra il tetto, al massimo ogni 5 minuti.
- "Arrivo" usa il passo degli ultimi 5 minuti. Il tempo comprende le soste, come quello di gara.
- I g/h contano i gel segnalati, non quelli presi davvero.
- Nessun avviso gel negli ultimi 10 minuti di gara.

## Compilazione

A ogni modifica di questo ramo GitHub ricompila, prova nel simulatore Garmin e aggiorna il ramo `gara-compilata`, con schermate ed esiti. Usa l'immagine [matco/connectiq-tester](https://github.com/matco/connectiq-tester), mantenuta dalla comunità.

## Modifiche

- 1.1.1 (30/12/2026): prima versione compilata; aggiunto il permesso che mancava per l'avviso gel a tutto schermo; il campo non si blocca più se al momento del gel è aperto un altro avviso; verde più acceso su sfondo nero.
- 1.1.0 (23/12/2026): profili separati per maratona e mezza, impostazioni dall'orologio.
