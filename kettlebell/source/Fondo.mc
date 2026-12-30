import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// Le scritte e l'anello cambiano al massimo una volta al secondo, la figura 15 volte.
// Qui si disegnano una volta sola su una tela a parte, poi si copiano: molto piu' leggero.
// La tela e' una sola per tutta l'app: a schermo intero pesa circa 400 KB.
// "vista" deve avere la funzione sfondo(dc); "chiave" cambia quando cambia quello che si legge.
module Fondo {
    var mTela = null;
    var mChiave = "";
    var mProvato = false;

    function disegna(dc, chiave, vista) {
        if (!mProvato) {
            mProvato = true;
            if (Graphics has :createBufferedBitmap) {
                try {
                    // get() blocca la tela in memoria: senza, l'orologio potrebbe svuotarla
                    mTela = Graphics.createBufferedBitmap({:width => dc.getWidth(), :height => dc.getHeight()}).get();
                } catch (e) {
                    mTela = null;
                }
            }
        }
        if (mTela == null) {
            vista.sfondo(dc);
            return;
        }
        if (!chiave.equals(mChiave)) {
            vista.sfondo(mTela.getDc());
            mChiave = chiave;
        }
        dc.drawBitmap(0, 0, mTela);
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
    }
}

// Misura quanto costa davvero un fotogramma e adatta il ritmo, cosi' i tasti restano pronti.
module Ritmo {
    const MINIMO = 66;
    const MASSIMO = 200;

    var mInizio = 0;
    var costo = 0;       // media in millisecondi

    function inizia() {
        mInizio = System.getTimer();
    }

    function finisce() {
        var ms = System.getTimer() - mInizio;
        costo = costo == 0 ? ms : (costo * 7 + ms) / 8;
    }

    // Millisecondi tra un fotogramma e l'altro: si lascia libero almeno un terzo del tempo.
    function periodo() {
        var p = costo * 3 / 2;
        if (p < MINIMO) {
            return MINIMO;
        }
        return p > MASSIMO ? MASSIMO : p;
    }
}
