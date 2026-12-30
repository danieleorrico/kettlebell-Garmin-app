import Toybox.Lang;
import Toybox.WatchUi;

module Navigazione {
    function voce(testo, sotto, id) {
        return new WatchUi.MenuItem(testo, sotto, id, null);
    }

    function apriPrincipale() {
        var m = new WatchUi.Menu2({:title => "Kettlebell"});
        m.addItem(voce("Allenati", "Scegli la routine", :allenati));
        var u = Memoria.leggi("ultima", null);
        if (u != null && Routine.scheda(u) != null) {
            m.addItem(voce("Ripeti l'ultimo", Routine.nome(u), :ripeti));
        }
        m.addItem(voce("Esercizi", Es.QUANTI.toString() + " con animazione", :esercizi));
        m.addItem(voce("Peso kettlebell", Memoria.pesoBase().toString() + " kg", :peso));
        m.addItem(voce("Storico", null, :storico));
        m.addItem(voce("Impostazioni", null, :impostazioni));
        WatchUi.pushView(m, new MenuPrincipale(), WatchUi.SLIDE_LEFT);
    }

    function apriRoutine() {
        var m = new WatchUi.Menu2({:title => "Routine"});
        for (var i = 0; i < Routine.NOMI.size(); i++) {
            m.addItem(voce(Routine.nome(i), Routine.riassunto(Routine.scheda(i)), i));
        }
        for (var j = 0; j < Routine.QUANTE_MIE; j++) {
            var id = Routine.PERSONALE + j;
            var s = Routine.scheda(id);
            m.addItem(voce(Routine.nome(id), s == null ? "Da creare" : Routine.riassunto(s), id));
        }
        WatchUi.pushView(m, new MenuRoutine(m), WatchUi.SLIDE_LEFT);
    }

    function apriScheda(id, voceRoutine) {
        var s = Routine.scheda(id);
        var stato = new StatoScheda(id, s, voceRoutine);
        stato.riempi();
        WatchUi.pushView(stato.menu, new MenuScheda(stato), WatchUi.SLIDE_LEFT);
    }

    function apriEsercizi() {
        var m = new WatchUi.Menu2({:title => "Esercizi"});
        for (var i = 0; i < Es.QUANTI; i++) {
            m.addItem(voce(Es.NOMI[i], Es.MUSCOLI[i], i));
        }
        WatchUi.pushView(m, new MenuEsercizi(), WatchUi.SLIDE_LEFT);
    }

    function apriStorico() {
        var m = new WatchUi.Menu2({:title => "Storico"});
        var s = Memoria.storico();
        for (var i = 0; i < s.size(); i++) {
            m.addItem(voce(s[i][1], Riepilogo.data(s[i]) + "  " + Fmt.NOMI[s[i][2]] + "  " + Riepilogo.risultato(s[i]), i));
        }
        if (s.size() == 0) {
            m.addItem(voce("Ancora vuoto", null, :niente));
        }
        WatchUi.pushView(m, new MenuStorico(), WatchUi.SLIDE_LEFT);
    }

    function apriImpostazioni() {
        var m = new WatchUi.Menu2({:title => "Impostazioni"});
        m.addItem(new WatchUi.ToggleMenuItem("Suoni", null, "suoni", Memoria.attiva("suoni"), null));
        m.addItem(new WatchUi.ToggleMenuItem("Vibrazione", null, "vibrazione", Memoria.attiva("vibrazione"), null));
        m.addItem(new WatchUi.ToggleMenuItem("Animazioni", null, "animazioni", Memoria.attiva("animazioni"), null));
        m.addItem(new WatchUi.ToggleMenuItem("Tocco come START", null, "tocco", Memoria.leggi("tocco", false), null));
        // utile per capire se le animazioni sono troppo pesanti per l'orologio
        m.addItem(voce("Fluidità", Ritmo.costo.toString() + " ms a fotogramma", "fluidita"));
        WatchUi.pushView(m, new MenuImpostazioni(), WatchUi.SLIDE_LEFT);
    }

    // Scelta degli esercizi: l'ordine in cui si spuntano e' l'ordine di esecuzione.
    function apriScelta(id, stato, voceRoutine) {
        var scelti = [];
        if (stato != null) {
            var l = stato.scheda[2];
            for (var i = 0; i < l.size(); i++) {
                scelti.add(l[i][0]);
            }
        }
        var m = new WatchUi.CheckboxMenu({:title => "Scegli in ordine"});
        for (var j = 0; j < Es.QUANTI; j++) {
            m.addItem(new WatchUi.CheckboxMenuItem(Es.NOMI[j], Es.MUSCOLI[j], j, scelti.indexOf(j) >= 0, null));
        }
        WatchUi.pushView(m, new MenuScelta(id, stato, voceRoutine, scelti), WatchUi.SLIDE_LEFT);
    }
}

class MenuPrincipale extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(voce) {
        var id = voce.getId();
        if (id == :allenati) {
            Navigazione.apriRoutine();
        } else if (id == :ripeti) {
            var u = Memoria.leggi("ultima", null);
            if (u != null && Routine.scheda(u) != null) {
                Navigazione.apriScheda(u, null);
            }
        } else if (id == :esercizi) {
            Navigazione.apriEsercizi();
        } else if (id == :peso) {
            var v = new SceltaNumero("Peso kettlebell", Memoria.pesoBase(), 1, 60, 1, "kg", new PesoBase(voce));
            WatchUi.pushView(v, new ComandiNumero(v), WatchUi.SLIDE_LEFT);
        } else if (id == :storico) {
            Navigazione.apriStorico();
        } else if (id == :impostazioni) {
            Navigazione.apriImpostazioni();
        }
    }
}

class MenuRoutine extends WatchUi.Menu2InputDelegate {
    var mMenu;

    function initialize(menu) {
        Menu2InputDelegate.initialize();
        mMenu = menu;
    }

    function onSelect(voce) {
        var id = voce.getId();
        if (Routine.scheda(id) == null) {
            Navigazione.apriScelta(id, null, voce);
        } else {
            Navigazione.apriScheda(id, voce);
        }
    }
}

class MenuEsercizi extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(voce) {
        var v = new SchermoEsercizio(voce.getId());
        WatchUi.pushView(v, new ComandiEsercizio(v), WatchUi.SLIDE_LEFT);
    }
}

class MenuStorico extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(voce) {
        if (voce.getId() == :niente) {
            return;
        }
        WatchUi.pushView(new SchermoRiepilogo(Memoria.storico()[voce.getId()]), new WatchUi.BehaviorDelegate(), WatchUi.SLIDE_LEFT);
    }
}

class MenuImpostazioni extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(voce) {
        if (voce.getId().equals("fluidita")) {
            return;
        }
        var interruttore = voce as WatchUi.ToggleMenuItem;
        Memoria.scrivi(interruttore.getId(), interruttore.isEnabled());
    }
}

class MenuScelta extends WatchUi.Menu2InputDelegate {
    var mId;
    var mStato;
    var mVoce;
    var mScelti;

    function initialize(id, stato, voceRoutine, scelti) {
        Menu2InputDelegate.initialize();
        mId = id;
        mStato = stato;
        mVoce = voceRoutine;
        mScelti = scelti;
    }

    function onSelect(voce) {
        var ex = voce.getId();
        if ((voce as WatchUi.CheckboxMenuItem).isChecked()) {
            if (mScelti.indexOf(ex) < 0) {
                mScelti.add(ex);
            }
        } else {
            mScelti.remove(ex);
        }
    }

    function ripetizioni(ex) {
        if (mStato != null) {
            var l = mStato.scheda[2];
            for (var i = 0; i < l.size(); i++) {
                if (l[i][0] == ex) {
                    return l[i][1];
                }
            }
        }
        return Es.RIPETIZIONI[ex];
    }

    function onDone() {
        if (mScelti.size() == 0) {
            return;
        }
        var lista = [];
        for (var i = 0; i < mScelti.size(); i++) {
            lista.add([mScelti[i], ripetizioni(mScelti[i])]);
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        if (mStato != null) {
            mStato.scheda[2] = lista;
            mStato.salva();
        } else {
            var s = [Fmt.AMRAP, [15, 0, 0], lista];
            Routine.salva(mId, s);
            if (mVoce != null) {
                mVoce.setSubLabel(Routine.riassunto(s));
            }
            Navigazione.apriScheda(mId, mVoce);
        }
    }
}
