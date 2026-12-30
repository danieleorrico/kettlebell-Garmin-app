import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Application;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.Timer;
import Toybox.WatchUi;

class SedutaView extends WatchUi.View {
    var seduta;
    private var mSession = null;
    private var mTimer = null;
    private var mForza;
    private var mPausa = false;
    private var mChiusa = false;

    function initialize(s, forza) {
        View.initialize();
        seduta = s;
        mForza = forza;
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        mSession = ActivityRecording.createSession({
            :name => forza ? "Forza" : "Mobilità",
            :sport => Activity.SPORT_TRAINING,
            :subSport => forza ? Activity.SUB_SPORT_STRENGTH_TRAINING : Activity.SUB_SPORT_YOGA
        });
        mSession.start();
        mTimer = new Timer.Timer();
        mTimer.start(method(:onTick), 1000, true);
    }

    function onTick() as Void {
        if (mPausa || mChiusa) {
            return;
        }
        var evento = seduta.tic();
        if (evento == 1) {
            vibra(100);
        } else if (evento == 2) {
            vibra(700);
        } else if (evento == 3) {
            mSession.addLap();
            vibra(1000);
        }
        WatchUi.requestUpdate();
    }

    private function vibra(ms) {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(100, ms)]);
        }
    }

    function start() {
        if (seduta.fase == FASE_FINE) {
            salva();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return;
        }
        if (seduta.premi()) {
            mSession.addLap();
        }
        WatchUi.requestUpdate();
    }

    function correggi(verso) {
        seduta.correggi(verso);
        WatchUi.requestUpdate();
    }

    function pausa() {
        mPausa = true;
        if (mSession.isRecording()) {
            mSession.stop();
        }
    }

    function riprendi() {
        mPausa = false;
        mSession.start();
        WatchUi.requestUpdate();
    }

    function salva() {
        chiudi();
        mSession.save();
        var nomi = seduta.fatte.keys();
        for (var i = 0; i < nomi.size(); i++) {
            Application.Storage.setValue(nomi[i], seduta.fatte[nomi[i]]);
        }
    }

    function scarta() {
        chiudi();
        mSession.discard();
    }

    private function chiudi() {
        mChiusa = true;
        mTimer.stop();
        if (mSession.isRecording()) {
            mSession.stop();
        }
        Sensor.setEnabledSensors([]);
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        if (seduta.fase == FASE_FINE) {
            disegnaFine(dc, cx, h);
            return;
        }

        // Avanzamento della seduta lungo il bordo
        dc.setPenWidth(8);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, h / 2, cx - 6);
        var gradi = 360 * seduta.indice() / seduta.totale();
        if (gradi > 0) {
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, h / 2, cx - 6, Graphics.ARC_CLOCKWISE, 90, (450 - gradi) % 360);
        }

        var p = seduta.passo();
        var info = Activity.getActivityInfo();
        var fc = "--";
        if (info != null && info.currentHeartRate != null) {
            fc = info.currentHeartRate.format("%d");
        }
        scrivi(dc, cx, h * 10 / 100, Graphics.FONT_XTINY, Graphics.COLOR_LT_GRAY, "FC " + fc);

        if (seduta.fase == FASE_RECUPERO) {
            var n = seduta.prossimo();
            scrivi(dc, cx, h * 25 / 100, Graphics.FONT_SMALL, Graphics.COLOR_BLUE, "Recupero");
            scrivi(dc, cx, h * 47 / 100, Graphics.FONT_NUMBER_HOT, Graphics.COLOR_WHITE, tempo(seduta.secondi));
            scrivi(dc, cx, h * 68 / 100, Graphics.FONT_XTINY, Graphics.COLOR_LT_GRAY, "poi");
            adatta(dc, cx, h * 76 / 100, w * 74 / 100, n[:ex][:n]);
            return;
        }

        var ex = p[:ex];
        adatta(dc, cx, h * 23 / 100, w * 78 / 100, ex[:n]);
        scrivi(dc, cx, h * 34 / 100, Graphics.FONT_XTINY, Graphics.COLOR_LT_GRAY, "serie " + p[:serie] + " di " + ex[:s]);

        if (seduta.fase == FASE_SERIE) {
            scrivi(dc, cx, h * 53 / 100, Graphics.FONT_NUMBER_HOT, Graphics.COLOR_WHITE, seduta.reps.format("%d"));
            if (ex[:x] != null) {
                scrivi(dc, cx, h * 70 / 100, Graphics.FONT_XTINY, Graphics.COLOR_WHITE, ex[:x]);
            }
            if (ex[:log] == true) {
                var prima = Application.Storage.getValue(ex[:n]);
                if (prima != null) {
                    scrivi(dc, cx, h * 79 / 100, Graphics.FONT_XTINY, Graphics.COLOR_YELLOW, "ultima volta " + elenco(prima));
                }
            }
            scrivi(dc, cx, h * 89 / 100, Graphics.FONT_XTINY, Graphics.COLOR_GREEN, "START = fatta");
        } else {
            var colore = seduta.fase == FASE_PRONTI ? Graphics.COLOR_ORANGE : Graphics.COLOR_WHITE;
            scrivi(dc, cx, h * 53 / 100, Graphics.FONT_NUMBER_HOT, colore, tempo(seduta.secondi));
            if (p[:lato] != null) {
                scrivi(dc, cx, h * 70 / 100, Graphics.FONT_SMALL, Graphics.COLOR_YELLOW, p[:lato]);
            }
            if (seduta.fase == FASE_PRONTI) {
                scrivi(dc, cx, h * 82 / 100, Graphics.FONT_XTINY, Graphics.COLOR_ORANGE, "in posizione");
            }
        }
    }

    private function disegnaFine(dc, cx, h) {
        scrivi(dc, cx, h * 20 / 100, Graphics.FONT_MEDIUM, Graphics.COLOR_GREEN, "Finita");
        var nomi = seduta.fatte.keys();
        for (var i = 0; i < nomi.size(); i++) {
            var y = h * (36 + i * 15) / 100;
            scrivi(dc, cx, y, Graphics.FONT_XTINY, Graphics.COLOR_LT_GRAY, nomi[i]);
            scrivi(dc, cx, y + h * 7 / 100, Graphics.FONT_XTINY, Graphics.COLOR_WHITE, elenco(seduta.fatte[nomi[i]]));
        }
        scrivi(dc, cx, h * 89 / 100, Graphics.FONT_XTINY, Graphics.COLOR_GREEN, "START = salva");
    }

    private function scrivi(dc, x, y, font, colore, s) {
        dc.setColor(colore, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, s, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Il carattere piu' grande che sta nella larghezza data
    private function adatta(dc, x, y, larghezza, s) {
        var fonts = [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
        var i = 0;
        while (i < fonts.size() - 1 && dc.getTextWidthInPixels(s, fonts[i]) > larghezza) {
            i++;
        }
        scrivi(dc, x, y, fonts[i], Graphics.COLOR_WHITE, s);
    }

    private function tempo(s) {
        return (s / 60).format("%d") + ":" + (s % 60).format("%02d");
    }

    private function elenco(a) {
        var s = "";
        for (var i = 0; i < a.size(); i++) {
            if (i > 0) {
                s = s + " - ";
            }
            s = s + a[i];
        }
        return s;
    }
}

class SedutaDelegate extends WatchUi.BehaviorDelegate {
    private var mView;

    function initialize(view) {
        BehaviorDelegate.initialize();
        mView = view;
    }

    function onSelect() {
        mView.start();
        return true;
    }

    function onPreviousPage() {
        mView.correggi(1);
        return true;
    }

    function onNextPage() {
        mView.correggi(-1);
        return true;
    }

    function onBack() {
        mView.pausa();
        var menu = new WatchUi.Menu2({:title => "In pausa"});
        menu.addItem(new WatchUi.MenuItem("Riprendi", null, :riprendi, null));
        menu.addItem(new WatchUi.MenuItem("Salva e chiudi", null, :salva, null));
        menu.addItem(new WatchUi.MenuItem("Scarta", "non si recupera", :scarta, null));
        WatchUi.pushView(menu, new PausaDelegate(mView), WatchUi.SLIDE_UP);
        return true;
    }
}

class PausaDelegate extends WatchUi.Menu2InputDelegate {
    private var mView;

    function initialize(view) {
        Menu2InputDelegate.initialize();
        mView = view;
    }

    function onSelect(item) {
        var id = item.getId();
        if (id == :riprendi) {
            onBack();
            return;
        }
        if (id == :salva) {
            mView.salva();
        } else {
            mView.scarta();
        }
        // Chiude il menu e poi la seduta
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() {
        mView.riprendi();
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
