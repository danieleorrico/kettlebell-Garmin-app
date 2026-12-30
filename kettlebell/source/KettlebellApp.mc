import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class KettlebellApp extends Application.AppBase {
    var allenamento = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStop(stato) {
        if (allenamento != null) {
            allenamento.emergenza();
        }
    }

    function getInitialView() {
        var v = new SchermoIniziale();
        return [v, new ComandiIniziali()];
    }
}

// Apertura: swing animato, peso in uso e invito a premere START.
class SchermoIniziale extends WatchUi.View {
    var mFigura;
    var mTimer;

    function initialize() {
        View.initialize();
        mFigura = new Figura(Es.SWING);
        mTimer = new Timer.Timer();
    }

    function onShow() {
        if (Memoria.attiva("animazioni")) {
            mTimer.start(method(:onTimer), Ritmo.periodo(), true);
        }
    }

    function onHide() {
        mTimer.stop();
    }

    function onTimer() as Void {
        WatchUi.requestUpdate();
    }

    function onUpdate(dc) {
        Ritmo.inizia();
        Fondo.disegna(dc, "casa|" + Memoria.pesoBase(), self);
        var ms = Memoria.attiva("animazioni") ? System.getTimer() : 700;
        mFigura.disegna(dc, dc.getWidth() / 2, 326, 320, 220, ms, false);
        Ritmo.finisce();
    }

    // Tutto tranne la figura
    function sfondo(dc) {
        var c = dc.getWidth() / 2;
        Tema.pulisci(dc);
        Tema.scrivi(dc, c, 70, "KETTLEBELL", 46, Tema.TESTO, 320);
        Tema.scrivi(dc, c, 366, Memoria.pesoBase().toString() + " kg", 44, Tema.ARANCIO, 200);
        Tema.scrivi(dc, c, 408, "START per iniziare", 26, Tema.GRIGIO, 230);
        Tema.segnaStart(dc, Tema.ARANCIO);
    }
}

class ComandiIniziali extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() {
        Navigazione.apriPrincipale();
        return true;
    }

    function onMenu() {
        return onSelect();
    }
}
