import Toybox.Application;
import Toybox.Lang;

// Tutto cio' che l'app ricorda tra un allenamento e l'altro.
module Memoria {
    const MAX_STORICO = 30;

    // Copia in memoria: a 15 fotogrammi al secondo non si puo' leggere sempre dalla flash.
    var mCopia = {};

    function leggi(chiave, predefinito) {
        if (!mCopia.hasKey(chiave)) {
            mCopia.put(chiave, Application.Storage.getValue(chiave));
        }
        var v = mCopia.get(chiave);
        return v == null ? predefinito : v;
    }

    function scrivi(chiave, valore) {
        mCopia.put(chiave, valore);
        Application.Storage.setValue(chiave, valore);
    }

    function cancella(chiave) {
        mCopia.remove(chiave);
        Application.Storage.deleteValue(chiave);
    }

    // --- Pesi: uno di base e, se serve, uno diverso per singolo esercizio ---

    function pesoBase() {
        return leggi("kg", 8);
    }

    function pesiPropri() {
        var p = leggi("pesi", null);
        if (p == null || p.size() != Es.QUANTI) {
            p = new [Es.QUANTI];
            for (var i = 0; i < p.size(); i++) {
                p[i] = 0;
            }
        }
        return p;
    }

    function peso(ex) {
        var p = pesiPropri()[ex];
        return p > 0 ? p : pesoBase();
    }

    function impostaPeso(ex, kg) {
        var p = pesiPropri();
        p[ex] = kg == pesoBase() ? 0 : kg;
        scrivi("pesi", p);
    }

    // --- Impostazioni si/no ---

    function attiva(nome) {
        return leggi(nome, true);
    }

    // --- Storico: [quando, routine, formato, durata s, giri, esercizi in piu', rip, kg totali, FC media, par] ---

    function storico() {
        return leggi("storico", []);
    }

    function aggiungiStorico(voce) {
        var s = [voce];
        s.addAll(storico());
        if (s.size() > MAX_STORICO) {
            s = s.slice(0, MAX_STORICO);
        }
        scrivi("storico", s);
    }

    // Ultima volta con la stessa routine, lo stesso formato e la stessa durata o gli stessi giri.
    function precedente(nome, formato, par0) {
        var s = storico();
        for (var i = 0; i < s.size(); i++) {
            if (s[i][1].equals(nome) && s[i][2] == formato && s[i][9] == par0) {
                return s[i];
            }
        }
        return null;
    }
}
