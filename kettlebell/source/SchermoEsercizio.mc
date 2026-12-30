import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Scheda di un esercizio: animazione, muscoli, tecnica, peso.
class SchermoEsercizio extends WatchUi.View {
    var ex;
    var mFigura;
    var mTimer;
    var mPeriodo = 0;

    function initialize(quale) {
        View.initialize();
        ex = quale;
        mFigura = new Figura(ex);
        mTimer = new Timer.Timer();
    }

    function onShow() {
        if (Memoria.attiva("animazioni")) {
            mPeriodo = Ritmo.periodo();
            mTimer.start(method(:onTimer), mPeriodo, true);
        }
    }

    function onHide() {
        mTimer.stop();
    }

    function onTimer() as Void {
        if (Ritmo.periodo() > mPeriodo + 15 || Ritmo.periodo() < mPeriodo - 15) {
            mPeriodo = Ritmo.periodo();
            mTimer.start(method(:onTimer), mPeriodo, true);
        }
        WatchUi.requestUpdate();
    }

    function sposta(verso) {
        ex = (ex + verso + Es.QUANTI) % Es.QUANTI;
        mFigura.carica(ex);
        WatchUi.requestUpdate();
    }

    function onUpdate(dc) {
        Ritmo.inizia();
        Fondo.disegna(dc, "scheda|" + ex + "|" + Memoria.peso(ex), self);
        var ms = Memoria.attiva("animazioni") ? System.getTimer() : 700;
        // gli esercizi per lato si alternano: due cicli a destra, due a sinistra
        var specchio = Es.perLato(ex) && (ms / (mFigura.mTot * 2)) % 2 == 1;
        mFigura.disegna(dc, dc.getWidth() / 2, 297, 330, 180, ms, specchio);
        Ritmo.finisce();
    }

    // Tutto tranne la figura
    function sfondo(dc) {
        var c = dc.getWidth() / 2;
        Tema.pulisci(dc);
        Tema.scrivi(dc, c, 60, Es.NOMI[ex], 36, Tema.TESTO, 300);
        Tema.scrivi(dc, c, 92, Es.MUSCOLI[ex], 26, Tema.ARANCIO, 320);
        Tema.scrivi(dc, c, 327, Es.TECNICA[ex][0], 28, Tema.TESTO, 380);
        Tema.scrivi(dc, c, 356, Es.TECNICA[ex][1], 28, Tema.TESTO, 360);
        var kg = Memoria.peso(ex).toString() + " kg";
        Tema.kettlebell(dc, c - 34, 398, 10, Tema.GRIGIO);
        dc.setColor(Tema.TESTO, Tema.TRASP);
        dc.drawText(c - 14, 393, Tema.font(32), kg, Tema.SC);
        Tema.scrivi(dc, c, 427, (ex + 1).toString() + "/" + Es.QUANTI, 24, Tema.GRIGIO, 100);
    }
}

class ComandiEsercizio extends WatchUi.BehaviorDelegate {
    var mV;

    function initialize(vista) {
        BehaviorDelegate.initialize();
        mV = vista;
    }

    function onNextPage() {
        mV.sposta(1);
        return true;
    }

    function onPreviousPage() {
        mV.sposta(-1);
        return true;
    }

    // START o tocco: peso solo per questo esercizio
    function onSelect() {
        var v = new SceltaNumero(Es.NOMI[mV.ex], Memoria.peso(mV.ex), 1, 60, 1, "kg", new PesoEsercizio(mV.ex, null));
        WatchUi.pushView(v, new ComandiNumero(v), WatchUi.SLIDE_LEFT);
        return true;
    }
}
