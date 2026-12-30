import Toybox.Activity;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

// Prove automatiche: entrano solo nella compilazione di prova, non nel campo dati.

(:test)
module Attrezzi {
    // Corre tutta la gara a passo costante; restituisce i calcoli all'arrivo.
    function corri(calc, metriAlSecondo, fc) {
        var t = 0;
        while (calc.dist < calc.total) {
            t += 1;
            calc.update(t, t * metriAlSecondo, fc);
        }
        return calc;
    }
}

// All'obiettivo esatto il distacco finale e' zero e i gel cadono ogni 45 minuti.
(:test)
function provaMaratona(logger) {
    var c = new RaceCalc();
    c.goal = 12600;
    c.caps = [162, 165, 0];
    Attrezzi.corri(c, c.total / 12600.0f, 160);
    Test.assert(c.elapsed >= 12599 && c.elapsed <= 12602);
    Test.assert(c.gap >= -2 && c.gap <= 2);
    Test.assertEqual(c.projected, c.elapsed);
    Test.assert(c.officialKm() > 42.1f && c.officialKm() < 42.3f);
    Test.assertEqual(c.gelCount, 4);
    Test.assertEqual(c.cap, 0);
    return true;
}

(:test)
function provaTetti(logger) {
    var c = new RaceCalc();
    c.caps = [162, 165, 0];
    Test.assertEqual(c.capAt(5), 162);
    Test.assertEqual(c.capAt(20), 165);
    Test.assertEqual(c.capAt(35), 0);
    for (var i = 1; i < 15; i++) {
        c.update(i, i * 3.3f, 168);
    }
    Test.assert(c.overCap());
    return true;
}

(:test)
function provaSchermate(logger) {
    var tela = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = tela.get().getDc();
    var f = new GaraField();
    f.onUpdate(dc);
    var info = new Activity.Info();
    for (var t = 0; t <= 9000; t += 10) {
        info.elapsedTime = t * 1000;
        info.elapsedDistance = t * 3.35f;
        info.currentHeartRate = 150 + t % 25;
        f.compute(info);
        if (t % 300 == 0) {
            f.onUpdate(dc);
        }
    }
    var piccola = Graphics.createBufferedBitmap({:width => 227, :height => 130});
    f.onUpdate(piccola.get().getDc());
    new GelAlert(2, 45).onUpdate(dc);
    return true;
}

(:test)
function provaImpostazioni(logger) {
    var tela = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = tela.get().getDc();
    for (var tipo = 0; tipo < 2; tipo++) {
        Application.Properties.setValue("gara", tipo);
        var m = new GaraMenu();
        for (var i = 1; i < m.voci.size(); i++) {
            var e = new EditorView(m, i);
            e.onUpdate(dc);
            e.cambia(1);
            e.cambia(-1);
            e.onUpdate(dc);
        }
        m.rinfresca();
    }
    Application.Properties.setValue("gara", 0);
    Test.assert(Config.orario(12600).equals("3:30:00"));
    return true;
}
