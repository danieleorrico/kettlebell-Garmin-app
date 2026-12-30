import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Sceglie un numero con SU e GIU' (o strisciando). Per i chili disegna una kettlebell che cresce.
// "esito" e' un oggetto con la funzione conferma(valore).
class SceltaNumero extends WatchUi.View {
    var titolo;
    var valore;
    var mMin;
    var mMax;
    var mPasso;
    var unita;
    var esito;

    function initialize(testo, iniziale, minimo, massimo, passo, misura, chiAscolta) {
        View.initialize();
        titolo = testo;
        valore = iniziale;
        mMin = minimo;
        mMax = massimo;
        mPasso = passo;
        unita = misura;
        esito = chiAscolta;
    }

    function cambia(verso) {
        valore += verso * mPasso;
        if (valore > mMax) {
            valore = mMin;
        } else if (valore < mMin) {
            valore = mMax;
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc) {
        var c = dc.getWidth() / 2;
        Tema.pulisci(dc);
        Tema.scrivi(dc, c, 62, titolo, 34, Tema.TESTO, 300);
        freccia(dc, c, 108, -1);
        freccia(dc, c, 372, 1);
        if (unita.equals("kg")) {
            var r = 66 + (valore > 32 ? 32 : valore);
            Tema.kettlebell(dc, c, 268, r, Tema.ARANCIO);
            Tema.scrivi(dc, c, 262, valore.toString(), 84, Tema.SFONDO, 150);
            Tema.scrivi(dc, c, 312, "kg", 30, Tema.SFONDO, 100);
        } else {
            Tema.scrivi(dc, c, 226, valore.toString(), 130, Tema.ARANCIO, 340);
            Tema.scrivi(dc, c, 312, unita, 36, Tema.GRIGIO, 300);
        }
        Tema.scrivi(dc, c, 410, "START conferma", 26, Tema.GRIGIO, 240);
        Tema.segnaStart(dc, Tema.TESTO);
    }

    function freccia(dc, x, y, verso) {
        dc.setColor(Tema.GRIGIO, Tema.TRASP);
        dc.fillPolygon([[x - 16, y - 8 * verso], [x + 16, y - 8 * verso], [x, y + 9 * verso]]);
    }
}

class ComandiNumero extends WatchUi.BehaviorDelegate {
    var mV;

    function initialize(vista) {
        BehaviorDelegate.initialize();
        mV = vista;
    }

    function conferma() {
        mV.esito.conferma(mV.valore);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onKey(e) {
        var k = e.getKey();
        if (k == WatchUi.KEY_UP) {
            mV.cambia(1);
        } else if (k == WatchUi.KEY_DOWN) {
            mV.cambia(-1);
        } else if (k == WatchUi.KEY_ENTER) {
            conferma();
        } else {
            return false;
        }
        return true;
    }

    function onSwipe(e) {
        var d = e.getDirection();
        if (d == WatchUi.SWIPE_UP) {
            mV.cambia(1);
        } else if (d == WatchUi.SWIPE_DOWN) {
            mV.cambia(-1);
        } else {
            return false;
        }
        return true;
    }

    // Tocco: meta' alta aumenta, meta' bassa diminuisce, centro conferma
    function onTap(e) {
        var y = e.getCoordinates()[1];
        if (y < 150) {
            mV.cambia(1);
        } else if (y > 330) {
            mV.cambia(-1);
        } else {
            conferma();
        }
        return true;
    }
}

// --- Cosa succede alla conferma -------------------------------------------

class PesoBase {
    var mVoce;

    function initialize(voceMenu) {
        mVoce = voceMenu;
    }

    function conferma(v) {
        Memoria.scrivi("kg", v);
        mVoce.setSubLabel(v.toString() + " kg");
    }
}

class PesoEsercizio {
    var mEx;
    var mVoce;

    function initialize(ex, voceMenu) {
        mEx = ex;
        mVoce = voceMenu;
    }

    function conferma(v) {
        Memoria.impostaPeso(mEx, v);
        if (mVoce != null) {
            mVoce.setSubLabel(Es.NOMI[mEx] + ", " + v + " kg");
        }
    }
}
