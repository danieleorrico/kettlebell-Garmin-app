import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Schermata durante l'allenamento: pagina 0 animazione, pagina 1 dati.
class SchermoLavoro extends WatchUi.View {
    var mA;
    var mPagina = 0;
    var mOra = 0;

    function initialize(allenamento) {
        View.initialize();
        mA = allenamento;
    }

    function cambiaPagina() {
        mPagina = 1 - mPagina;
        WatchUi.requestUpdate();
    }

    function colore(m) {
        if (m.fase == Fase.PRONTI) {
            return Tema.GIALLO;
        } else if (m.fase == Fase.RECUPERO) {
            return Tema.AZZURRO;
        }
        return Tema.ARANCIO;
    }

    // Riga in alto: formato e posizione nell'allenamento
    function intestazione(m) {
        if (m.fase == Fase.PRONTI) {
            return Fmt.NOMI[m.formato];
        }
        if (m.formato == Fmt.AMRAP) {
            return "AMRAP  giro " + m.giro;
        } else if (m.formato == Fmt.EMOM) {
            return "EMOM  " + (m.passo + 1) + "/" + m.passiTotali();
        } else if (m.formato == Fmt.SERIE) {
            if (m.fase == Fase.RECUPERO) {
                return "Poi serie " + (m.giro < m.par[0] ? m.giro + 1 : 1) + "/" + m.par[0];
            }
            return "Serie " + m.giro + "/" + m.par[0];
        }
        return Fmt.NOMI[m.formato] + "  " + m.giro + "/" + m.par[0];
    }

    function tempo(m, ora) {
        var r = m.resta(ora);
        if (r < 0) {
            return Tema.mmss(m.trascorso(ora));
        }
        return Tema.mmss(r + 999);
    }

    function onUpdate(dc) {
        var m = mA.motore;
        if (m.fase == Fase.FINE) {
            Riepilogo.disegna(dc, mA.voce(), true);
            return;
        }
        Ritmo.inizia();
        mOra = System.getTimer();
        var riposo = m.fase == Fase.RECUPERO;
        var voce = riposo ? m.prossimo() : m.lista[m.indice];
        var fc = mA.frequenza();
        // quello che cambia le scritte: tempo mostrato, fase, esercizio, giro, lato, peso, FC
        var chiave = "lavoro|" + m.indice + "|" + tempo(m, mOra) + "|" + m.fase + "|" + voce[0] + "|" + m.giro + "|" + m.passo + "|" + mPagina
            + "|" + (m.secondoLato() ? 1 : 0) + "|" + Memoria.peso(voce[0]) + "|" + (fc == null ? 0 : fc) + "|" + m.ripTot;
        Fondo.disegna(dc, chiave, self);
        if (mPagina == 0) {
            mA.figura.disegna(dc, dc.getWidth() / 2, 317, 322, 196, mA.tempoFigura(), m.secondoLato());
        }
        if (m.pausa) {
            fascia(dc, "IN PAUSA");
        }
        Ritmo.finisce();
    }

    // Tutto tranne la figura
    function sfondo(dc) {
        var m = mA.motore;
        var ora = mOra;
        Tema.pulisci(dc);
        var col = colore(m);
        Tema.anello(dc, m.quota(ora), col);
        if (mPagina == 1) {
            dati(dc, m, ora, col);
            return;
        }
        var c = dc.getWidth() / 2;
        Tema.scrivi(dc, c, 41, intestazione(m), 27, Tema.GRIGIO, 158);
        Tema.scrivi(dc, c, 84, tempo(m, ora), 66, col, 300);

        var riposo = m.fase == Fase.RECUPERO;
        var voce = riposo ? m.prossimo() : m.lista[m.indice];
        var ex = voce[0];
        var titolo = Es.NOMI[ex];
        if (riposo) {
            titolo = "Poi: " + titolo;
        }
        Tema.scrivi(dc, c, 345, titolo, 36, Tema.TESTO, 360);
        dettagli(dc, c, 386, m, voce, col);
        battito(dc, c, 423, 25);
    }

    // Ripetizioni a sinistra, peso a destra con la kettlebell
    function dettagli(dc, c, y, m, voce, col) {
        var ex = voce[0];
        var sx;
        if (Fmt.aTempo(m.formato)) {
            sx = "";
            if (Es.perLato(ex)) {
                sx = m.secondoLato() ? "altro lato" : "cambio a metà";
            }
        } else {
            sx = Es.testoRip(ex, voce[1]);
        }
        var kg = Memoria.peso(ex).toString() + " kg";
        var px = 36;
        var f;
        var ls;
        var tot;
        do {
            px -= 2;
            f = Tema.font(px);
            ls = sx.length() > 0 ? dc.getTextWidthInPixels(sx, f) + 22 : 0;
            tot = ls + 30 + dc.getTextWidthInPixels(kg, f);
        } while (px > 22 && tot > Tema.corda(dc, y, px));
        var x = c - tot / 2;
        if (ls > 0) {
            dc.setColor(col, Tema.TRASP);
            dc.drawText(x, y, f, sx, Tema.SC);
        }
        Tema.kettlebell(dc, x + ls + 11, y + 6, 10, Tema.GRIGIO);
        dc.setColor(Tema.TESTO, Tema.TRASP);
        dc.drawText(x + ls + 30, y, f, kg, Tema.SC);
    }

    function battito(dc, c, y, px) {
        var fc = mA.frequenza();
        var t = fc == null ? "--" : fc.toString();
        var f = Tema.font(px);
        var x = c - (dc.getTextWidthInPixels(t, f) + 26) / 2;
        cuore(dc, x + 9, y, 5);
        dc.setColor(Tema.TESTO, Tema.TRASP);
        dc.drawText(x + 26, y, f, t, Tema.SC);
    }

    function cuore(dc, x, y, r) {
        dc.setColor(Tema.ROSSO, Tema.TRASP);
        dc.fillCircle(x - r + 1, y - 2, r);
        dc.fillCircle(x + r - 1, y - 2, r);
        dc.fillPolygon([[x - 2 * r + 1, y], [x + 2 * r - 1, y], [x, y + 2 * r]]);
    }

    function fascia(dc, testo) {
        dc.setColor(Tema.SFONDO, Tema.TRASP);
        dc.fillRectangle(0, 190, dc.getWidth(), 74);
        Tema.scrivi(dc, dc.getWidth() / 2, 227, testo, 48, Tema.GIALLO, 380);
    }

    function dati(dc, m, ora, col) {
        var c = dc.getWidth() / 2;
        Tema.scrivi(dc, c, 46, intestazione(m), 28, Tema.GRIGIO, 170);
        Tema.scrivi(dc, c, 116, tempo(m, ora), 96, col, 330);
        var voce = m.fase == Fase.RECUPERO ? m.prossimo() : m.lista[m.indice];
        Tema.scrivi(dc, c, 184, (m.fase == Fase.RECUPERO ? "Poi: " : "") + Es.NOMI[voce[0]], 34, Tema.TESTO, 390);
        if (Fmt.aTempo(m.formato)) {
            casella(dc, 130, 252, "giro", m.giro.toString() + "/" + m.par[0]);
            casella(dc, 324, 252, "esercizio", (m.indice + 1).toString() + "/" + m.lista.size());
        } else {
            casella(dc, 130, 252, "ripetizioni", m.ripTot.toString());
            casella(dc, 324, 252, "kg totali", m.volume.toString());
        }
        casella(dc, 134, 340, "tempo", Tema.mmss(m.trascorso(ora)));
        var fc = mA.frequenza();
        casella(dc, 320, 340, "FC", fc == null ? "--" : fc.toString());
    }

    function casella(dc, x, y, etichetta, valore) {
        Tema.scrivi(dc, x, y, valore, 46, Tema.TESTO, 130);
        Tema.scrivi(dc, x, y + 38, etichetta, 26, Tema.GRIGIO, 150);
    }
}

class ComandiLavoro extends WatchUi.BehaviorDelegate {
    var mA;
    var mVista;

    function initialize(allenamento, vista) {
        BehaviorDelegate.initialize();
        mA = allenamento;
        mVista = vista;
    }

    function start() {
        if (mA.motore.fase == Fase.FINE) {
            chiudiSalvando(mA);
            return true;
        } else if (mA.motore.pausa) {
            mA.riprendi();
        } else if (!mA.fatto() && Fmt.aTempo(mA.motore.formato)) {
            menuPausa();
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onKey(e) {
        if (e.getKey() == WatchUi.KEY_ENTER) {
            return start();
        }
        return false;
    }

    // Il tocco conta come START solo se lo si vuole: con la kettlebell sul polso partirebbe da solo.
    function onTap(e) {
        if (mA.motore.fase == Fase.FINE || Memoria.leggi("tocco", false)) {
            return start();
        }
        return true;
    }

    function onNextPage() {
        if (mA.motore.fase != Fase.FINE) {
            mVista.cambiaPagina();
        }
        return true;
    }

    function onPreviousPage() {
        return onNextPage();
    }

    function onMenu() {
        return onBack();
    }

    function onBack() {
        if (mA.motore.fase == Fase.FINE) {
            menuFine();
        } else {
            menuPausa();
        }
        return true;
    }

    function menuPausa() {
        mA.pausa();
        if (mA.motore.fase == Fase.FINE) {
            // il tempo e' scaduto proprio adesso
            WatchUi.requestUpdate();
            return;
        }
        var m = mA.motore;
        var menu = new WatchUi.Menu2({:title => "In pausa"});
        menu.addItem(new WatchUi.MenuItem("Riprendi", null, :riprendi, null));
        if (m.annullabile()) {
            menu.addItem(new WatchUi.MenuItem("Annulla ultima serie", null, :annulla, null));
        }
        if (m.fase != Fase.PRONTI) {
            if (m.formato != Fmt.EMOM && !(Fmt.aTempo(m.formato) && m.fase == Fase.LAVORO)) {
                menu.addItem(new WatchUi.MenuItem(m.fase == Fase.RECUPERO ? "Salta il recupero" : "Salta esercizio", null, :salta, null));
            }
            var ex = m.fase == Fase.RECUPERO ? m.prossimo()[0] : m.es();
            menu.addItem(new WatchUi.MenuItem("Cambia peso", Es.NOMI[ex] + ", " + Memoria.peso(ex) + " kg", :peso, null));
            menu.addItem(new WatchUi.MenuItem("Termina", "Poi salvi o elimini", :termina, null));
        }
        menu.addItem(new WatchUi.MenuItem("Elimina", "Non salva nulla", :elimina, null));
        WatchUi.pushView(menu, new MenuPausa(mA), WatchUi.SLIDE_UP);
    }

    function menuFine() {
        var menu = new WatchUi.Menu2({:title => "Allenamento"});
        menu.addItem(new WatchUi.MenuItem("Salva", null, :salva, null));
        menu.addItem(new WatchUi.MenuItem("Elimina", null, :elimina, null));
        WatchUi.pushView(menu, new MenuFine(mA), WatchUi.SLIDE_UP);
    }
}

class MenuPausa extends WatchUi.Menu2InputDelegate {
    var mA;

    function initialize(allenamento) {
        Menu2InputDelegate.initialize();
        mA = allenamento;
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        mA.riprendi();
    }

    function onSelect(voce) {
        var id = voce.getId();
        if (id == :riprendi) {
            onBack();
        } else if (id == :annulla) {
            onBack();
            mA.annulla();
        } else if (id == :salta) {
            onBack();
            mA.salta();
        } else if (id == :peso) {
            var m = mA.motore;
            var ex = m.fase == Fase.RECUPERO ? m.prossimo()[0] : m.es();
            var v = new SceltaNumero(Es.NOMI[ex], Memoria.peso(ex), 1, 60, 1, "kg", new PesoEsercizio(ex, voce));
            WatchUi.pushView(v, new ComandiNumero(v), WatchUi.SLIDE_LEFT);
        } else if (id == :termina) {
            mA.termina();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :elimina) {
            chiediElimina(mA);
        }
    }
}

class MenuFine extends WatchUi.Menu2InputDelegate {
    var mA;

    function initialize(allenamento) {
        Menu2InputDelegate.initialize();
        mA = allenamento;
    }

    function onSelect(voce) {
        if (voce.getId() == :salva) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            chiudiSalvando(mA);
        } else {
            chiediElimina(mA);
        }
    }
}

// Salva e torna alla scheda da cui si era partiti.
function chiudiSalvando(allenamento) {
    allenamento.salva();
    allenamento.avvisa(Attention.TONE_STOP, 70, 250);
    WatchUi.popView(WatchUi.SLIDE_DOWN);
}

function chiediElimina(allenamento) {
    var menu = new WatchUi.Menu2({:title => "Eliminare?"});
    menu.addItem(new WatchUi.MenuItem("No", null, :no, null));
    menu.addItem(new WatchUi.MenuItem("Sì, elimina", null, :si, null));
    WatchUi.pushView(menu, new ConfermaElimina(allenamento), WatchUi.SLIDE_LEFT);
}

// Sopra la schermata di lavoro ci sono due menu: vanno chiusi tutti e tre.
class ConfermaElimina extends WatchUi.Menu2InputDelegate {
    var mA;

    function initialize(allenamento) {
        Menu2InputDelegate.initialize();
        mA = allenamento;
    }

    function onSelect(voce) {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        if (voce.getId() == :si) {
            mA.elimina();
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }
}
