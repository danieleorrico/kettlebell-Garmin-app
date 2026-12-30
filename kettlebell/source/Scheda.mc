import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// La routine aperta: contenuto, menu che la mostra, riga da aggiornare nell'elenco routine.
class StatoScheda {
    var id;
    var scheda;
    var menu;
    var voceRoutine;

    function initialize(quale, contenuto, voce) {
        id = quale;
        scheda = contenuto;
        voceRoutine = voce;
        menu = new WatchUi.Menu2({:title => Routine.nome(quale)});
    }

    function aggiungi(testo, sotto, chiave) {
        menu.addItem(new WatchUi.MenuItem(testo, sotto, chiave, null));
    }

    function riempi() {
        while (menu.getItem(0) != null) {
            menu.deleteItem(0);
        }
        var f = scheda[0];
        aggiungi("Inizia", "", :via);
        aggiungi("Formato", "", :formato);
        if (f == Fmt.AMRAP || f == Fmt.EMOM) {
            aggiungi("Durata", "", :p0);
        } else {
            aggiungi(f == Fmt.SERIE ? "Serie" : "Giri", "", :p0);
        }
        if (f == Fmt.EMOM) {
            aggiungi("Si riparte ogni", "", :p1);
        } else if (Fmt.aTempo(f)) {
            aggiungi("Lavoro", "", :p1);
            aggiungi("Recupero", "", :p2);
        } else if (f == Fmt.SERIE) {
            aggiungi("Recupero", "", :p1);
        }
        aggiungi("Peso kettlebell", "", :peso);
        aggiungi("Ripetizioni e pesi", "", :lista);
        aggiungi("Cambia esercizi", "", :scegli);
        aggiungi(id >= Routine.PERSONALE ? "Elimina routine" : "Ripristina", "", :azzera);
        etichette();
    }

    function sotto(chiave, testo) {
        var i = menu.findItemById(chiave);
        if (i >= 0) {
            menu.getItem(i).setSubLabel(testo);
        }
    }

    function etichette() {
        var f = scheda[0];
        var p = scheda[1];
        sotto(:via, Routine.riassunto(scheda));
        sotto(:formato, Fmt.NOMI[f]);
        sotto(:p0, (f == Fmt.AMRAP || f == Fmt.EMOM) ? p[0].toString() + " min" : p[0].toString());
        sotto(:p1, p[1].toString() + " s");
        sotto(:p2, p[2].toString() + " s");
        sotto(:peso, Memoria.pesoBase().toString() + " kg");
        sotto(:lista, scheda[2].size() == 1 ? "1 esercizio" : scheda[2].size().toString() + " esercizi");
        sotto(:scegli, "Spuntali in ordine");
        sotto(:azzera, id >= Routine.PERSONALE ? "La cancella" : "Torna a com'era");
        if (voceRoutine != null) {
            voceRoutine.setSubLabel(Routine.riassunto(scheda));
        }
    }

    function salva() {
        Routine.salva(id, scheda);
        etichette();
    }

    function cambiaFormato(f) {
        if (f != scheda[0]) {
            scheda[0] = f;
            scheda[1] = [Fmt.BASE[f][0], Fmt.BASE[f][1], Fmt.BASE[f][2]];
        }
        riempi();
        salva();
    }
}

class MenuScheda extends WatchUi.Menu2InputDelegate {
    var mS;

    function initialize(stato) {
        Menu2InputDelegate.initialize();
        mS = stato;
    }

    function numero(titolo, posto, minimo, massimo, passo, unita) {
        var v = new SceltaNumero(titolo, mS.scheda[1][posto], minimo, massimo, passo, unita, new Parametro(mS, posto));
        WatchUi.pushView(v, new ComandiNumero(v), WatchUi.SLIDE_LEFT);
    }

    function onSelect(voce) {
        var id = voce.getId();
        var f = mS.scheda[0];
        if (id == :via) {
            inizia();
        } else if (id == :formato) {
            formati();
        } else if (id == :p0) {
            if (f == Fmt.AMRAP) {
                numero("Durata", 0, 1, 60, 1, "minuti");
            } else if (f == Fmt.EMOM) {
                numero("Durata", 0, 4, 60, 1, "minuti");
            } else {
                numero(f == Fmt.SERIE ? "Serie" : "Giri", 0, 1, 20, 1, f == Fmt.SERIE ? "serie" : "giri");
            }
        } else if (id == :p1) {
            if (f == Fmt.EMOM) {
                numero("Si riparte ogni", 1, 30, 180, 10, "secondi");
            } else if (f == Fmt.SERIE) {
                numero("Recupero", 1, 0, 300, 5, "secondi");
            } else {
                numero("Lavoro", 1, 10, 300, 5, "secondi");
            }
        } else if (id == :p2) {
            numero("Recupero", 2, 0, 300, 5, "secondi");
        } else if (id == :peso) {
            var v = new SceltaNumero("Peso kettlebell", Memoria.pesoBase(), 1, 60, 1, "kg", new PesoBase(voce));
            WatchUi.pushView(v, new ComandiNumero(v), WatchUi.SLIDE_LEFT);
        } else if (id == :lista) {
            elenco();
        } else if (id == :scegli) {
            Navigazione.apriScelta(mS.id, mS, null);
        } else if (id == :azzera) {
            azzera();
        }
    }

    function inizia() {
        Memoria.scrivi("ultima", mS.id);
        var a = new Allenamento(mS.id, mS.scheda);
        Application.getApp().allenamento = a;
        var v = new SchermoLavoro(a);
        WatchUi.pushView(v, new ComandiLavoro(a, v), WatchUi.SLIDE_LEFT);
        a.avviaTimer();
    }

    function formati() {
        var m = new WatchUi.Menu2({:title => "Formato"});
        for (var i = 0; i < Fmt.NOMI.size(); i++) {
            m.addItem(new WatchUi.MenuItem(Fmt.NOMI[i], Fmt.SPIEGA[i], i, null));
        }
        m.setFocus(mS.scheda[0]);
        WatchUi.pushView(m, new MenuFormato(mS), WatchUi.SLIDE_LEFT);
    }

    function elenco() {
        var m = new WatchUi.Menu2({:title => "Esercizi"});
        var l = mS.scheda[2];
        for (var i = 0; i < l.size(); i++) {
            m.addItem(new WatchUi.MenuItem(Es.NOMI[l[i][0]], descrivi(l[i]), i, null));
        }
        WatchUi.pushView(m, new MenuElenco(mS), WatchUi.SLIDE_LEFT);
    }

    function azzera() {
        Routine.ripristina(mS.id);
        if (mS.id >= Routine.PERSONALE) {
            if (mS.voceRoutine != null) {
                mS.voceRoutine.setSubLabel("Da creare");
            }
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        } else {
            mS.scheda = Routine.predefinita(mS.id);
            mS.riempi();
            WatchUi.requestUpdate();
        }
    }
}

function descrivi(riga) {
    return Es.testoRip(riga[0], riga[1]) + ", " + Memoria.peso(riga[0]) + " kg";
}

class Parametro {
    var mS;
    var mPosto;

    function initialize(stato, posto) {
        mS = stato;
        mPosto = posto;
    }

    function conferma(v) {
        mS.scheda[1][mPosto] = v;
        mS.salva();
    }
}

class MenuFormato extends WatchUi.Menu2InputDelegate {
    var mS;

    function initialize(stato) {
        Menu2InputDelegate.initialize();
        mS = stato;
    }

    function onSelect(voce) {
        mS.cambiaFormato(voce.getId());
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Elenco degli esercizi della routine: per ognuno ripetizioni, peso o animazione.
class MenuElenco extends WatchUi.Menu2InputDelegate {
    var mS;

    function initialize(stato) {
        Menu2InputDelegate.initialize();
        mS = stato;
    }

    function onSelect(voce) {
        var riga = mS.scheda[2][voce.getId()];
        var m = new WatchUi.Menu2({:title => Es.NOMI[riga[0]]});
        m.addItem(new WatchUi.MenuItem("Ripetizioni", Es.testoRip(riga[0], riga[1]), :rip, null));
        m.addItem(new WatchUi.MenuItem("Peso", Memoria.peso(riga[0]).toString() + " kg", :peso, null));
        m.addItem(new WatchUi.MenuItem("Guarda", "Animazione e tecnica", :guarda, null));
        WatchUi.pushView(m, new MenuRiga(mS, riga, voce), WatchUi.SLIDE_LEFT);
    }
}

class MenuRiga extends WatchUi.Menu2InputDelegate {
    var mS;
    var mRiga;
    var mVoce;

    function initialize(stato, riga, voceElenco) {
        Menu2InputDelegate.initialize();
        mS = stato;
        mRiga = riga;
        mVoce = voceElenco;
    }

    function onSelect(voce) {
        var id = voce.getId();
        var ex = mRiga[0];
        var v;
        if (id == :rip) {
            var unita = Es.passi(ex) ? "passi" : "ripetizioni";
            if (Es.perLato(ex)) {
                unita = unita + " per lato";
            }
            v = new SceltaNumero(Es.NOMI[ex], mRiga[1], 1, 100, 1, unita, new RigaRip(mS, mRiga, voce, mVoce));
            WatchUi.pushView(v, new ComandiNumero(v), WatchUi.SLIDE_LEFT);
        } else if (id == :peso) {
            v = new SceltaNumero(Es.NOMI[ex], Memoria.peso(ex), 1, 60, 1, "kg", new RigaPeso(mRiga, voce, mVoce));
            WatchUi.pushView(v, new ComandiNumero(v), WatchUi.SLIDE_LEFT);
        } else {
            v = new SchermoEsercizio(ex);
            WatchUi.pushView(v, new ComandiEsercizio(v), WatchUi.SLIDE_LEFT);
        }
    }
}

class RigaRip {
    var mS;
    var mRiga;
    var mVoce;
    var mElenco;

    function initialize(stato, riga, voce, voceElenco) {
        mS = stato;
        mRiga = riga;
        mVoce = voce;
        mElenco = voceElenco;
    }

    function conferma(v) {
        mRiga[1] = v;
        mS.salva();
        mVoce.setSubLabel(Es.testoRip(mRiga[0], v));
        mElenco.setSubLabel(descrivi(mRiga));
    }
}

class RigaPeso {
    var mRiga;
    var mVoce;
    var mElenco;

    function initialize(riga, voce, voceElenco) {
        mRiga = riga;
        mVoce = voce;
        mElenco = voceElenco;
    }

    function conferma(v) {
        Memoria.impostaPeso(mRiga[0], v);
        mVoce.setSubLabel(v.toString() + " kg");
        mElenco.setSubLabel(descrivi(mRiga));
    }
}
