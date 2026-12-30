import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

// Prove automatiche: entrano solo nella compilazione di prova (monkeyc -t), non nell'app.

(:test)
module Attrezzi {
    function tela() {
        return Graphics.createBufferedBitmap({:width => 454, :height => 454});
    }

    // Porta a termine una scheda con un orologio finto; restituisce il motore.
    function corri(scheda, passoMs) {
        var m = new Motore(scheda, 0, 10000);
        var t = 0;
        while (m.fase != Fase.FINE && t < 4000000) {
            t += passoMs;
            m.aggiorna(t);
            m.fatto(t);
            m.eventi = [];
        }
        return m;
    }
}

// Ogni esercizio ha i suoi fotogrammi, della misura giusta, e la tabella dei tempi torna.
(:test)
function provaAnimazioni(logger) {
    var tela = Attrezzi.tela();
    var dc = tela.get().getDc();
    for (var ex = 0; ex < Es.QUANTI; ex++) {
        var f = new Figura(ex);
        var n = f.mImmagini.size();
        Test.assertMessage(n >= 8 && f.mTot > 500, "pochi fotogrammi: " + ex);
        var visti = 0;
        for (var i = 0; i < n; i++) {
            var img = f.immagine(i);
            Test.assertMessage(img.getWidth() <= 320 && img.getHeight() <= 192, "immagine troppo grande: " + ex);
        }
        var prima = -1;
        for (var t = 0; t < f.mTot; t += 20) {
            var i = f.indice(t);
            Test.assertMessage(i >= 0 && i < n, "fotogramma inesistente: " + ex);
            // si passa da un fotogramma a quello vicino, senza salti
            if (prima >= 0 && i != prima) {
                visti++;
                var salto = (i - prima).abs();
                Test.assertMessage(salto <= 1 || salto == n - 1 || ex == Es.AFFONDI || ex == Es.SWINGSQUAT, "salto nell'esercizio " + ex);
            }
            prima = i;
        }
        Test.assert(visti >= n - 1);
        f.disegna(dc, 227, 316, f.mTot / 3, false);
        f.disegna(dc, 227, 316, f.mTot / 3, true);
    }
    return true;
}

(:test)
function provaLibreria(logger) {
    var tela = Attrezzi.tela();
    var dc = tela.get().getDc();
    for (var ex = 0; ex < Es.QUANTI; ex++) {
        var v = new SchermoEsercizio(ex);
        v.onUpdate(dc);
    }
    var n = new SceltaNumero("Peso kettlebell", 8, 1, 60, 1, "kg", null);
    n.onUpdate(dc);
    n.cambia(1);
    Test.assertEqual(n.valore, 9);
    var i = new SchermoIniziale();
    i.onUpdate(dc);
    return true;
}

(:test)
function provaFormati(logger) {
    var l = [[Es.SWING, 15], [Es.REMATORE, 10]];
    var a = Attrezzi.corri([Fmt.AMRAP, [5, 0, 0], l], 20000);
    Test.assertEqual(a.trascorso(0), 300000);
    var e = Attrezzi.corri([Fmt.EMOM, [6, 60, 0], l], 25000);
    Test.assertEqual(e.ripTot, 3 * 15 + 3 * 20);
    var t = Attrezzi.corri([Fmt.TABATA, [4, 20, 10], l], 1000);
    Test.assertEqual(t.trascorso(0), 230000);
    var p = Attrezzi.corri([Fmt.PERTEMPO, [3, 0, 0], l], 30000);
    Test.assertEqual(p.ripTot, 105);
    Test.assertEqual(p.giriFatti, 3);
    var s = Attrezzi.corri([Fmt.SERIE, [3, 60, 0], l], 30000);
    Test.assertEqual(s.ripTot, 105);
    return true;
}

(:test)
function provaSchede(logger) {
    for (var id = 0; id < Routine.NOMI.size(); id++) {
        var st = new StatoScheda(id, Routine.predefinita(id), null);
        for (var f = 0; f < Fmt.NOMI.size(); f++) {
            st.cambiaFormato(f);
            Test.assert(Routine.riassunto(st.scheda).length() > 3);
        }
        Routine.ripristina(id);
    }
    Memoria.impostaPeso(Es.REMATORE, 12);
    Test.assertEqual(Memoria.peso(Es.REMATORE), 12);
    Memoria.impostaPeso(Es.REMATORE, Memoria.pesoBase());
    Test.assertEqual(Memoria.peso(Es.REMATORE), Memoria.pesoBase());
    return true;
}

// Allenamento vero: registrazione, suoni, giri, schermate, riepilogo.
(:test)
function provaAllenamento(logger) {
    var tela = Attrezzi.tela();
    var dc = tela.get().getDc();
    var a = new Allenamento(0, [Fmt.PERTEMPO, [1, 0, 0], [[Es.SWING, 15], [Es.SPINTA, 8]]]);
    var v = new SchermoLavoro(a);
    v.onUpdate(dc);
    a.fatto();
    v.onUpdate(dc);
    v.cambiaPagina();
    v.onUpdate(dc);
    v.cambiaPagina();
    a.pausa();
    v.onUpdate(dc);
    a.riprendi();
    a.fatto();
    v.onUpdate(dc);
    a.fatto();
    Test.assertEqual(a.motore.fase, Fase.FINE);
    v.onUpdate(dc);
    Test.assertEqual(a.voce()[6], 31);
    a.elimina();
    return true;
}
