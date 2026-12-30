import Toybox.Application;
import Toybox.Lang;

module Config {
    function num(key) {
        var v = Application.Properties.getValue(key);
        if (v == null) {
            return 0;
        }
        return v.toNumber();
    }

    function mezza() {
        return num("gara") == 1;
    }

    // Ogni tipo di gara ha i suoi obiettivi e tetti: m = maratona, h = mezza
    function prefisso() {
        return mezza() ? "h" : "m";
    }

    function orario(s) {
        if (s == null) {
            return "--";
        }
        var hours = s / 3600;
        var m = s % 3600 / 60;
        var sec = s % 60;
        if (hours > 0) {
            return hours.format("%d") + ":" + m.format("%02d") + ":" + sec.format("%02d");
        }
        return m.format("%d") + ":" + sec.format("%02d");
    }
}
