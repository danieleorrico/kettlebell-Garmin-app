import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Menu delle impostazioni sull'orologio. Mostra solo le voci del tipo di gara scelto.
class GaraMenu extends WatchUi.Menu2 {
    // :k chiave, :t titolo, :u unita', :g true = chiave diversa per maratona e mezza
    var voci = [
        {:k => "gara", :t => "Tipo di gara", :u => "tipo", :g => false},
        {:k => "Obiettivo", :t => "Obiettivo", :u => "tempo", :g => true},
        {:k => "Tetto1", :t => "Tetto FC 1", :u => "fc", :g => true},
        {:k => "Fine1", :t => "Tetto 1 fino al", :u => "km", :g => true},
        {:k => "Tetto2", :t => "Tetto FC 2", :u => "fc", :g => true},
        {:k => "Fine2", :t => "Tetto 2 fino al", :u => "km", :g => true},
        {:k => "Tetto3", :t => "Tetto FC 3 (finale)", :u => "fc", :g => true},
        {:k => "gelPrimo", :t => "Primo gel", :u => "min", :g => false},
        {:k => "gelOgni", :t => "Un gel ogni", :u => "min", :g => false},
        {:k => "gelCarbo", :t => "Carboidrati per gel", :u => "g", :g => false},
        {:k => "margine", :t => "Margine GPS", :u => "per mille", :g => false}
    ];

    function initialize() {
        Menu2.initialize({:title => "Gara"});
        for (var i = 0; i < voci.size(); i++) {
            addItem(new WatchUi.MenuItem(voci[i][:t], valore(i), i, null));
        }
    }

    function chiave(i) {
        return voci[i][:g] ? Config.prefisso() + voci[i][:k] : voci[i][:k];
    }

    function valore(i) {
        var u = voci[i][:u];
        var v = Config.num(chiave(i));
        if (u.equals("tipo")) {
            return v == 1 ? "Mezza maratona" : "Maratona";
        }
        if (u.equals("tempo")) {
            return Config.orario(v);
        }
        if (u.equals("fc")) {
            return v == 0 ? "nessuno" : v.toString() + " bpm";
        }
        if (u.equals("km")) {
            return "km " + v;
        }
        if (u.equals("min") && v == 0) {
            return "niente gel";
        }
        return v.toString() + " " + u;
    }

    function rinfresca() {
        for (var i = 0; i < voci.size(); i++) {
            getItem(i).setSubLabel(valore(i));
        }
        WatchUi.requestUpdate();
    }
}

class GaraMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var mMenu;

    function initialize(menu) {
        Menu2InputDelegate.initialize();
        mMenu = menu;
    }

    function onSelect(item) {
        var i = item.getId();
        if (i == 0) {
            // Maratona <-> mezza: cambia subito, e con lei tutte le voci sotto
            Application.Properties.setValue("gara", Config.mezza() ? 0 : 1);
            mMenu.rinfresca();
            return;
        }
        var view = new EditorView(mMenu, i);
        WatchUi.pushView(view, new EditorDelegate(view), WatchUi.SLIDE_LEFT);
    }
}

// Modifica un valore. Il tempo ha tre campi (ore, minuti, secondi), il resto uno.
class EditorView extends WatchUi.View {
    private var mMenu;
    private var mVoce;
    private var mTempo;
    private var mFc;
    private var mCampi;
    private var mCampo = 0;

    function initialize(menu, voce) {
        View.initialize();
        mMenu = menu;
        mVoce = voce;
        var u = menu.voci[voce][:u];
        mTempo = u.equals("tempo");
        mFc = u.equals("fc");
        var v = Config.num(menu.chiave(voce));
        if (mTempo) {
            mCampi = [v / 3600, v % 3600 / 60, v % 60];
        } else {
            mCampi = [v];
        }
    }

    function cambia(verso) {
        var v = mCampi[mCampo] + verso;
        if (mTempo) {
            var giro = mCampo == 0 ? 10 : 60;
            v = (v + giro) % giro;
        } else if (mFc) {
            // 0 = nessun tetto; tra 0 e 100 non ha senso fermarsi
            if (verso > 0 && v < 100) {
                v = 150;
            } else if (verso < 0 && v < 100) {
                v = 0;
            } else if (v > 220) {
                v = 220;
            }
        } else if (v < 0) {
            v = 0;
        } else if (v > 200) {
            v = 200;
        }
        mCampi[mCampo] = v;
        WatchUi.requestUpdate();
    }

    // START: campo successivo, poi salva e torna al menu
    function conferma() {
        if (mCampo < mCampi.size() - 1) {
            mCampo++;
            WatchUi.requestUpdate();
            return;
        }
        var v = mCampi[0];
        if (mTempo) {
            v = mCampi[0] * 3600 + mCampi[1] * 60 + mCampi[2];
        }
        // Un obiettivo di zero minuti non e' un obiettivo: resta quello di prima
        if (!mTempo || v >= 600) {
            Application.Properties.setValue(mMenu.chiave(mVoce), v);
        }
        mMenu.rinfresca();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        scrivi(dc, w / 2, h * 15 / 100, Graphics.FONT_XTINY, Graphics.COLOR_BLUE, Config.mezza() ? "Mezza" : "Maratona");
        scrivi(dc, w / 2, h * 27 / 100, Graphics.FONT_SMALL, Graphics.COLOR_WHITE, mMenu.voci[mVoce][:t]);
        if (mTempo) {
            var nomi = ["ore", "min", "sec"];
            for (var i = 0; i < 3; i++) {
                var x = w * (24 + i * 26) / 100;
                var c = i == mCampo ? Graphics.COLOR_YELLOW : Graphics.COLOR_WHITE;
                scrivi(dc, x, h * 50 / 100, Graphics.FONT_LARGE, c, mCampi[i].format("%02d"));
                scrivi(dc, x, h * 63 / 100, Graphics.FONT_XTINY, Graphics.COLOR_LT_GRAY, nomi[i]);
            }
        } else if (mFc && mCampi[0] == 0) {
            scrivi(dc, w / 2, h * 50 / 100, Graphics.FONT_LARGE, Graphics.COLOR_YELLOW, "nessuno");
        } else {
            scrivi(dc, w / 2, h * 50 / 100, Graphics.FONT_NUMBER_HOT, Graphics.COLOR_YELLOW, mCampi[0].format("%d"));
            scrivi(dc, w / 2, h * 68 / 100, Graphics.FONT_XTINY, Graphics.COLOR_LT_GRAY, mFc ? "bpm" : mMenu.voci[mVoce][:u]);
        }
        scrivi(dc, w / 2, h * 84 / 100, Graphics.FONT_XTINY, Graphics.COLOR_GREEN, mCampo < mCampi.size() - 1 ? "START = avanti" : "START = salva");
    }

    private function scrivi(dc, x, y, font, colore, s) {
        dc.setColor(colore, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, s, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

class EditorDelegate extends WatchUi.BehaviorDelegate {
    private var mView;

    function initialize(view) {
        BehaviorDelegate.initialize();
        mView = view;
    }

    function onPreviousPage() {
        mView.cambia(1);
        return true;
    }

    function onNextPage() {
        mView.cambia(-1);
        return true;
    }

    function onSelect() {
        mView.conferma();
        return true;
    }
}
