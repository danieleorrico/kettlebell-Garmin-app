import Toybox.Lang;

module Fase {
    enum { PRONTI, LAVORO, RECUPERO, FINE }
}

// Cronometro e conteggi dell'allenamento. Non sa nulla dello schermo:
// riceve l'ora in millisecondi e lascia in "eventi" quello che e' successo.
class Motore {
    var formato;
    var par;
    var lista;

    var fase = Fase.PRONTI;
    var pausa = false;
    var indice = 0;        // esercizio corrente
    var giro = 1;          // giro corrente (o serie corrente)
    var passo = 0;         // intervallo corrente, per EMOM
    var giriFatti = 0;
    var ripTot = 0;
    var volume = 0;        // kg x ripetizioni
    var eventi = [];

    var mInizioFase = 0;
    var mDurFase = 0;      // 0 = senza scadenza
    var mInizio = 0;
    var mOraPausa = 0;
    var mFine = 0;
    var mBip = -1;
    var mMeta = false;
    var mPila = [];        // per annullare l'ultima serie

    function initialize(scheda, ora, attesa) {
        formato = scheda[0];
        par = scheda[1];
        lista = scheda[2];
        mInizioFase = ora;
        mDurFase = attesa;
    }

    function es() {
        return lista[indice][0];
    }

    function rip() {
        return lista[indice][1];
    }

    function evento(nome, dati) {
        eventi.add([nome, dati]);
    }

    function passiTotali() {
        return par[0] * 60 / par[1];
    }

    // --- Tempi -----------------------------------------------------------

    function adesso(ora) {
        if (fase == Fase.FINE) {
            return mFine;
        }
        return pausa ? mOraPausa : ora;
    }

    function trascorso(ora) {
        if (fase == Fase.PRONTI) {
            return 0;
        }
        return adesso(ora) - mInizio;
    }

    function totaleAmrap() {
        return par[0] * 60000;
    }

    // Millisecondi che mancano: alla fine della fase o, nell'AMRAP, dell'allenamento. -1 = nessuna scadenza.
    function resta(ora) {
        var t = adesso(ora);
        var r = -1;
        if (fase == Fase.FINE) {
            return 0;
        }
        if (mDurFase > 0) {
            r = mInizioFase + mDurFase - t;
        } else if (formato == Fmt.AMRAP) {
            r = mInizio + totaleAmrap() - t;
        }
        return r;
    }

    // Quota trascorsa da 0 a 1, per l'anello
    function quota(ora) {
        var r = resta(ora);
        if (r < 0) {
            // senza scadenza: avanzamento dell'intero allenamento
            var n = lista.size();
            var fatti = formato == Fmt.SERIE ? indice * par[0] + giro - 1 : (giro - 1) * n + indice;
            return fatti.toFloat() / (n * par[0]);
        }
        var tot = mDurFase > 0 ? mDurFase : totaleAmrap();
        return 1.0 - r.toFloat() / tot;
    }

    function metti(ora) {
        if (!pausa && fase != Fase.FINE) {
            aggiorna(ora);
            if (fase != Fase.FINE) {
                pausa = true;
                mOraPausa = ora;
            }
        }
    }

    function riprendi(ora) {
        if (pausa) {
            var d = ora - mOraPausa;
            mInizio += d;
            mInizioFase += d;
            pausa = false;
        }
    }

    // --- Avanzamento -----------------------------------------------------

    function aggiorna(ora) {
        if (pausa) {
            return;
        }
        var ancora = true;
        while (ancora && fase != Fase.FINE) {
            ancora = false;
            if (formato == Fmt.AMRAP && fase != Fase.PRONTI && ora - mInizio >= totaleAmrap()) {
                chiudi(mInizio + totaleAmrap());
            } else if (mDurFase > 0 && ora - mInizioFase >= mDurFase) {
                scaduta(mInizioFase + mDurFase);
                ancora = true;
            }
        }
        if (fase == Fase.FINE) {
            return;
        }
        var r = resta(ora);
        if (r >= 0) {
            var s = (r + 999) / 1000;
            if (s != mBip) {
                mBip = s;
                if (s >= 1 && s <= 3) {
                    evento(:bip, s);
                }
            }
        }
        if (fase == Fase.LAVORO && Fmt.aTempo(formato) && !mMeta && Es.perLato(es())
                && ora - mInizioFase >= mDurFase / 2) {
            mMeta = true;
            evento(:meta, null);
        }
    }

    function secondoLato() {
        return mMeta;
    }

    function entraLavoro(t) {
        fase = Fase.LAVORO;
        mInizioFase = t;
        mMeta = false;
        mBip = -1;
        if (formato == Fmt.EMOM || Fmt.aTempo(formato)) {
            mDurFase = par[1] * 1000;
        } else {
            mDurFase = 0;
        }
        evento(:lavoro, null);
    }

    function entraRecupero(t, durata) {
        fase = Fase.RECUPERO;
        mInizioFase = t;
        mDurFase = durata;
        mBip = -1;
        evento(:recupero, null);
    }

    function scaduta(t) {
        if (fase == Fase.PRONTI) {
            mInizio = t;
            entraLavoro(t);
        } else if (fase == Fase.RECUPERO) {
            evento(:finePausa, null);
            avanza();
            entraLavoro(t);
        } else {
            // finito un intervallo di lavoro
            conta(t);
            if (ultimo()) {
                chiudi(t);
            } else if (Fmt.aTempo(formato) && par[2] > 0) {
                entraRecupero(t, par[2] * 1000);
            } else {
                avanza();
                entraLavoro(t);
            }
        }
    }

    // Tasto START durante l'allenamento. Falso se in questa fase non ha effetto.
    function fatto(ora) {
        if (pausa || fase == Fase.FINE) {
            return false;
        }
        aggiorna(ora);
        if (fase == Fase.FINE) {
            return true;
        }
        if (fase == Fase.PRONTI) {
            scaduta(ora);
            return true;
        }
        if (Fmt.aTempo(formato)) {
            return false;
        }
        if (fase == Fase.RECUPERO) {
            if (formato != Fmt.SERIE) {
                return false;
            }
            scaduta(ora);
            return true;
        }
        mPila.add([indice, giro, giriFatti, ripTot, volume]);
        if (mPila.size() > 20) {
            mPila = mPila.slice(1, null);
        }
        conta(ora);
        if (ultimo()) {
            chiudi(ora);
        } else if (formato == Fmt.EMOM) {
            entraRecupero(ora, mInizioFase + mDurFase - ora);
        } else if (formato == Fmt.SERIE && par[1] > 0) {
            entraRecupero(ora, par[1] * 1000);
        } else {
            avanza();
            entraLavoro(ora);
        }
        return true;
    }

    // Passa oltre senza contare le ripetizioni.
    function salta(ora) {
        if (fase == Fase.PRONTI) {
            scaduta(ora);
        } else if (fase == Fase.RECUPERO && formato != Fmt.EMOM) {
            evento(:finePausa, null);
            avanza();
            entraLavoro(ora);
        } else if (formato == Fmt.EMOM || Fmt.aTempo(formato)) {
            return false;
        } else if (ultimo()) {
            chiudi(ora);
        } else {
            evento(:saltato, null);
            avanza();
            entraLavoro(ora);
        }
        return true;
    }

    function annullabile() {
        return mPila.size() > 0 && fase != Fase.FINE
            && (formato == Fmt.AMRAP || formato == Fmt.PERTEMPO || formato == Fmt.SERIE);
    }

    // Torna alla serie precedente (START premuto per sbaglio).
    function annulla(ora) {
        if (!annullabile()) {
            return;
        }
        var u = mPila[mPila.size() - 1];
        mPila = mPila.slice(0, mPila.size() - 1);
        indice = u[0];
        giro = u[1];
        giriFatti = u[2];
        ripTot = u[3];
        volume = u[4];
        entraLavoro(ora);
    }

    function conta(t) {
        var ex = es();
        var r = 0;
        var kg = Memoria.peso(ex);
        if (!Fmt.aTempo(formato)) {
            r = rip() * (Es.perLato(ex) ? 2 : 1);
            if (!Es.passi(ex)) {
                ripTot += r;
                volume += r * kg;
            }
        }
        evento(:serie, [ex, r, kg]);
    }

    function ultimo() {
        if (formato == Fmt.AMRAP) {
            return false;
        } else if (formato == Fmt.EMOM) {
            return passo >= passiTotali() - 1;
        }
        return indice == lista.size() - 1 && giro == par[0];
    }

    function avanza() {
        passo++;
        if (formato == Fmt.SERIE) {
            giro++;
            if (giro > par[0]) {
                giro = 1;
                indice++;
            }
            return;
        }
        indice++;
        if (indice >= lista.size()) {
            indice = 0;
            giro++;
            giriFatti++;
            if (formato == Fmt.AMRAP || formato == Fmt.PERTEMPO) {
                evento(:giro, giro);
            }
        }
    }

    // [esercizio, ripetizioni, giro] di quello che viene dopo
    function prossimo() {
        var i = indice;
        if (formato == Fmt.SERIE) {
            if (giro >= par[0]) {
                i++;
            }
            i = i < lista.size() ? i : 0;
        } else {
            i = (indice + 1) % lista.size();
        }
        return lista[i];
    }

    function chiudi(t) {
        if (formato != Fmt.AMRAP && formato != Fmt.SERIE && indice == lista.size() - 1) {
            giriFatti++;
        }
        fase = Fase.FINE;
        mFine = t;
        mDurFase = 0;
        evento(:fine, null);
    }

    // Fine anticipata dal menu di pausa
    function interrompi() {
        if (fase == Fase.FINE) {
            return;
        }
        var t = pausa ? mOraPausa : mInizioFase;
        if (fase == Fase.PRONTI) {
            mInizio = t;
        }
        pausa = false;
        fase = Fase.FINE;
        mFine = t;
        mDurFase = 0;
    }
}
