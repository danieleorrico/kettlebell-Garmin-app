import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Riepilogo di un allenamento, appena finito o dallo storico.
module Riepilogo {
    function risultato(v) {
        if (v[2] == Fmt.AMRAP) {
            var t = v[4].toString() + (v[4] == 1 ? " giro" : " giri");
            return v[5] > 0 ? t + " +" + v[5] : t;
        }
        return Tema.mmss(v[3] * 1000);
    }

    function data(v) {
        var g = Gregorian.info(new Time.Moment(v[0]), Time.FORMAT_SHORT);
        return g.day.toString() + "/" + g.month;
    }

    // Confronto con l'ultima volta: solo dove il risultato e' una gara con se stessi.
    function confronto(v) {
        if (v[2] != Fmt.AMRAP && v[2] != Fmt.PERTEMPO) {
            return "";
        }
        var p = Memoria.precedente(v[1], v[2], v[9]);
        return p == null ? "" : "Scorsa volta: " + risultato(p);
    }

    function disegna(dc, v, nuovo) {
        var c = dc.getWidth() / 2;
        Tema.pulisci(dc);
        Tema.anello(dc, 1.0, nuovo ? Tema.VERDE : Tema.TRACCIA);
        Tema.scrivi(dc, c, 50, nuovo ? "Finito" : data(v), 28, Tema.GRIGIO, 200);
        Tema.scrivi(dc, c, 88, v[1], 38, Tema.TESTO, 320);
        Tema.scrivi(dc, c, 124, Fmt.NOMI[v[2]], 28, Tema.GRIGIO, 300);
        Tema.scrivi(dc, c, 175, risultato(v), 70, Tema.VERDE, 390);
        if (nuovo) {
            var t = confronto(v);
            if (t.length() > 0) {
                Tema.scrivi(dc, c, 231, t, 28, Tema.TESTO, 400);
            }
        }
        var conta = !Fmt.aTempo(v[2]);
        casella(dc, 96, 281, conta ? v[6].toString() : "--", "rip");
        casella(dc, 227, 281, conta ? v[7].toString() : "--", "kg totali");
        casella(dc, 358, 281, v[8] > 0 ? v[8].toString() : "--", "FC media");
        if (v[2] == Fmt.AMRAP) {
            Tema.scrivi(dc, c, 358, "Durata " + Tema.mmss(v[3] * 1000), 28, Tema.GRIGIO, 300);
        }
        if (nuovo) {
            Tema.scrivi(dc, c, 398, "START salva", 30, Tema.VERDE, 260);
            Tema.segnaStart(dc, Tema.TESTO);
        }
    }

    function casella(dc, x, y, valore, etichetta) {
        Tema.scrivi(dc, x, y, valore, 42, Tema.TESTO, 124);
        Tema.scrivi(dc, x, y + 34, etichetta, 24, Tema.GRIGIO, 124);
    }
}

class SchermoRiepilogo extends WatchUi.View {
    var mV;

    function initialize(voce) {
        View.initialize();
        mV = voce;
    }

    function onUpdate(dc) {
        Riepilogo.disegna(dc, mV, false);
    }
}
