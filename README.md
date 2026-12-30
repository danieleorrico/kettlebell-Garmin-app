# Kettlebell, versione beta per lo store Garmin

Stesso codice del ramo `main`, con nome e identificativo diversi: Garmin chiede un id separato per la beta. Sull'orologio compare come "Kettlebell beta". Uso e tasti sono spiegati nel [README di main](../main/README.md).

## Una volta sola: la chiave di firma

Tutti gli aggiornamenti vanno firmati con la stessa chiave. **Se si perde, l'app pubblicata non si può più aggiornare**, nemmeno chiedendo a Garmin. Non va mai messa nel repo.

1. Nel Terminale del Mac:

   ```
   K=~/.garmin_developer_key.der; [ -f $K ] || openssl genrsa 4096 | openssl pkcs8 -topk8 -outform DER -nocrypt -out $K; chmod 600 $K; base64 -i $K | pbcopy
   ```

   Crea la chiave, se non c'è già, e la copia negli appunti.
2. Su GitHub: Settings > Secrets and variables > Actions > New repository secret. Nome `CHIAVE_GARMIN`, valore: incolla.
3. Fai una copia del file `.garmin_developer_key.der` in un posto sicuro, per esempio il gestore delle password.
4. Actions > Compila beta > Run workflow, scegliendo il ramo `beta`.

Alla fine il pacchetto `kettlebell-beta.iq` è nel ramo [beta-compilata](../../tree/beta-compilata). Senza il segreto la compilazione gira lo stesso, ma il pacchetto non viene pubblicato.

## Caricamento

1. Vai su [Submit an App](https://developer.garmin.com/connect-iq/submit-an-app) ed entra con il tuo account Garmin.
2. Carica `kettlebell-beta.iq` e spunta **Beta App**.
3. Testi e immagini sono nella cartella [store](store).
4. Dopo l'invio, scarica la beta dal pannello sviluppatore sul sito: dall'app del telefono potrebbe non comparire.
5. Quando funziona, cancella `kettlebell.prg` da `GARMIN/APPS`, altrimenti sull'orologio restano due app. Pesi e storico non passano dall'una all'altra.

## Passaggio alla versione pubblica

Si pubblica dal codice di `main`, che ha il suo id, senza spuntare "Beta App".
