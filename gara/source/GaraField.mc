import Toybox.Activity;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class GaraField extends WatchUi.DataField {
    const OVER_BEFORE_ALERT = 20; // secondi sopra il tetto prima di vibrare
    const ALERT_EVERY = 300;      // non piu' di un avviso FC ogni 5 minuti
    const GEL_BANNER = 30;        // secondi in cui resta la scritta GEL ORA

    private var mCalc;
    private var mNome = "";
    private var mRunning = false;
    private var mOverSince = null;
    private var mLastHrAlert = -1000;
    private var mLastGel = -1;
    private var mGelAt = -1000;

    function initialize() {
        DataField.initialize();
        mCalc = new RaceCalc();
        loadSettings();
    }

    function loadSettings() {
        var mezza = Config.mezza();
        var p = Config.prefisso();
        mNome = mezza ? "Mezza" : "Maratona";
        mCalc.goal = Config.num(p + "Obiettivo");
        mCalc.official = mezza ? 21097.5f : 42195.0f;
        mCalc.total = mCalc.official * (1000 + Config.num("margine")) / 1000;
        mCalc.caps = [Config.num(p + "Tetto1"), Config.num(p + "Tetto2"), Config.num(p + "Tetto3")];
        mCalc.ends = [Config.num(p + "Fine1"), Config.num(p + "Fine2")];
        mCalc.gelFirst = Config.num("gelPrimo") * 60;
        mCalc.gelEvery = Config.num("gelOgni") * 60;
        mCalc.gelCarbs = Config.num("gelCarbo");
    }

    function onTimerStart() {
        // Rilegge le impostazioni, se cambiate dall'orologio con il campo gia' aperto
        loadSettings();
        mRunning = true;
    }

    function onTimerResume() {
        mRunning = true;
    }

    function onTimerPause() {
        mRunning = false;
    }

    function onTimerStop() {
        mRunning = false;
    }

    function onTimerReset() {
        mRunning = false;
        mCalc.reset();
        mOverSince = null;
        mLastHrAlert = -1000;
        mLastGel = -1;
        mGelAt = -1000;
    }

    function compute(info) {
        var t = 0;
        var d = 0.0f;
        if (info.elapsedTime != null) {
            t = info.elapsedTime / 1000;
        }
        if (info.elapsedDistance != null) {
            d = info.elapsedDistance;
        }
        mCalc.update(t, d, info.currentHeartRate);
        if (mRunning) {
            checkHr();
            checkGel();
        }
    }

    private function checkHr() {
        if (!mCalc.overCap()) {
            mOverSince = null;
            return;
        }
        if (mOverSince == null) {
            mOverSince = mCalc.elapsed;
        }
        if (mCalc.elapsed - mOverSince >= OVER_BEFORE_ALERT && mCalc.elapsed - mLastHrAlert >= ALERT_EVERY) {
            mLastHrAlert = mCalc.elapsed;
            buzz(1);
        }
    }

    private function checkGel() {
        // Al primo giro prende solo nota, cosi' non avvisa a sproposito
        if (mLastGel >= 0 && mCalc.gelCount > mLastGel && !nearFinish()) {
            mGelAt = mCalc.elapsed;
            buzz(3);
            // Se e' gia' aperto un avviso o le impostazioni, showAlert da' errore e il campo si
            // fermerebbe in gara: restano la vibrazione e la scritta GEL ORA.
            try {
                showAlert(new GelAlert(mCalc.gelCount, mCalc.gelCarbs));
            } catch (e) {
            }
        }
        mLastGel = mCalc.gelCount;
    }

    private function nearFinish() {
        return mCalc.projected != null && mCalc.projected - mCalc.elapsed < 600;
    }

    private function buzz(times) {
        if (!(Attention has :vibrate)) {
            return;
        }
        var p = [];
        for (var i = 0; i < times; i++) {
            p.add(new Attention.VibeProfile(100, 500));
            p.add(new Attention.VibeProfile(0, 250));
        }
        Attention.vibrate(p);
    }

    function onUpdate(dc) {
        var bg = getBackgroundColor();
        var fg = Graphics.COLOR_WHITE;
        if (bg != Graphics.COLOR_BLACK) {
            fg = Graphics.COLOR_BLACK;
        }
        dc.setColor(fg, bg);
        dc.clear();
        if (dc.getHeight() >= 400) {
            drawFull(dc, fg);
        } else {
            drawSmall(dc, fg);
        }
    }

    // Verde acceso su sfondo nero, scuro su sfondo bianco
    private function verde(fg) {
        return fg == Graphics.COLOR_WHITE ? Graphics.COLOR_GREEN : Graphics.COLOR_DK_GREEN;
    }

    private function hrColor(fg) {
        if (mCalc.cap <= 0 || mCalc.hrAvg == null) {
            return fg;
        }
        if (mCalc.hrAvg > mCalc.cap) {
            return Graphics.COLOR_RED;
        }
        if (mCalc.hrAvg > mCalc.cap - 3) {
            return Graphics.COLOR_ORANGE;
        }
        return verde(fg);
    }

    private function gelNow() {
        return mCalc.elapsed - mGelAt < GEL_BANNER;
    }

    private function text(dc, x, y, font, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, s, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawFull(dc, fg) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var left = w * 29 / 100;
        var right = w * 71 / 100;
        var hc = hrColor(fg);

        // Anello esterno del colore della FC: si legge con la coda dell'occhio
        if (mCalc.cap > 0 && mCalc.hrAvg != null) {
            dc.setColor(hc, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(10);
            dc.drawCircle(cx, h / 2, cx - 6);
        }

        text(dc, cx, h * 10 / 100, Graphics.FONT_XTINY, fg, mCalc.elapsed == 0 ? mNome : "km " + mCalc.officialKm().format("%.1f"));
        text(dc, cx, h * 28 / 100, Graphics.FONT_NUMBER_HOT, hc, mCalc.hr == null ? "--" : mCalc.hr.format("%d"));
        text(dc, cx, h * 44 / 100, Graphics.FONT_XTINY, fg, mCalc.cap > 0 ? "tetto " + mCalc.cap.format("%d") : "nessun tetto");

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(w * 10 / 100, h * 50 / 100, w * 90 / 100, h * 50 / 100);
        dc.drawLine(w * 14 / 100, h * 73 / 100, w * 86 / 100, h * 73 / 100);

        // Prima del via mostra l'obiettivo, per controllare di avere il profilo giusto
        var via = mCalc.elapsed == 0;
        text(dc, left, h * 55 / 100, Graphics.FONT_XTINY, fg, via ? "obiettivo" : "arrivo");
        text(dc, left, h * 64 / 100, Graphics.FONT_MEDIUM, fg, Config.orario(via ? mCalc.goal : mCalc.projected));

        var gapText = "--";
        var gapLabel = "distacco";
        var gapColor = fg;
        if (mCalc.gap != null) {
            var g = mCalc.gap;
            if (g > 0) {
                gapLabel = "ritardo";
                gapColor = Graphics.COLOR_RED;
                gapText = Config.orario(g);
            } else {
                gapLabel = "vantaggio";
                gapColor = verde(fg);
                gapText = Config.orario(-g);
            }
        }
        text(dc, right, h * 55 / 100, Graphics.FONT_XTINY, fg, gapLabel);
        text(dc, right, h * 64 / 100, Graphics.FONT_MEDIUM, gapColor, gapText);

        if (gelNow()) {
            text(dc, cx, h * 82 / 100, Graphics.FONT_MEDIUM, Graphics.COLOR_ORANGE, "GEL " + mCalc.gelCount + " ORA");
        } else {
            text(dc, cx, h * 80 / 100, Graphics.FONT_SMALL, fg, mCalc.gelIn == null ? (mCalc.gelEvery > 0 ? "gel finiti" : "senza gel") : "gel tra " + Config.orario(mCalc.gelIn));
        }
        if (mCalc.carbsPerHour != null) {
            text(dc, cx, h * 91 / 100, Graphics.FONT_XTINY, fg, mCalc.carbsPerHour.format("%d") + " g/h");
        }
    }

    // Se il campo sta in un riquadro piccolo: FC (o avviso gel) e distacco
    private function drawSmall(dc, fg) {
        var cx = dc.getWidth() / 2;
        var h = dc.getHeight();
        if (gelNow()) {
            text(dc, cx, h / 2, Graphics.FONT_MEDIUM, Graphics.COLOR_ORANGE, "GEL ORA");
            return;
        }
        var top = mCalc.hr == null ? "--" : mCalc.hr.format("%d");
        if (mCalc.cap > 0) {
            top = top + "/" + mCalc.cap.format("%d");
        }
        text(dc, cx, h * 35 / 100, Graphics.FONT_MEDIUM, hrColor(fg), top);
        var low = "--";
        if (mCalc.gap != null) {
            low = mCalc.gap > 0 ? "+" + Config.orario(mCalc.gap) : "-" + Config.orario(-mCalc.gap);
        }
        text(dc, cx, h * 72 / 100, Graphics.FONT_SMALL, fg, low);
    }
}

class GelAlert extends WatchUi.DataFieldAlert {
    private var mN;
    private var mCarbs;

    function initialize(n, carbs) {
        DataFieldAlert.initialize();
        mN = n;
        mCarbs = carbs;
    }

    function onUpdate(dc) {
        var j = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(dc.getWidth() / 2, dc.getHeight() * 40 / 100, Graphics.FONT_LARGE, "Gel " + mN, j);
        dc.drawText(dc.getWidth() / 2, dc.getHeight() * 58 / 100, Graphics.FONT_SMALL, mCarbs + " g, con acqua", j);
    }
}
