import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

// Prove automatiche: entrano solo nella compilazione di prova, non nell'app.

// Porta in fondo ogni scheda: START dopo 35 secondi a serie, recuperi interi.
(:test)
function provaSchede(logger) {
    var tutte = [:kettlebell, :elastici, :mobilita];
    for (var k = 0; k < tutte.size(); k++) {
        var s = new Seduta(Schede.get(tutte[k]));
        var sec = 0;
        var lavoro = 0;
        while (s.fase != FASE_FINE && sec < 9000) {
            sec++;
            if (s.fase == FASE_SERIE) {
                lavoro++;
                if (lavoro >= 35) {
                    lavoro = 0;
                    s.correggi(-1);
                    s.premi();
                }
            } else {
                s.tic();
            }
        }
        logger.debug("minuti " + sec / 60 + ", passi " + s.totale());
        Test.assertEqual(s.fase, FASE_FINE);
        Test.assert(sec > 600 && sec < 2700);
    }
    return true;
}

(:test)
function provaSchermate(logger) {
    var tela = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = tela.get().getDc();
    var tutte = [:kettlebell, :elastici, :mobilita];
    for (var k = 0; k < tutte.size(); k++) {
        var v = new SedutaView(new Seduta(Schede.get(tutte[k])), tutte[k] != :mobilita);
        var giri = 0;
        while (v.seduta.fase != FASE_FINE && giri < 400) {
            v.onUpdate(dc);
            v.start();
            giri++;
        }
        v.onUpdate(dc);
        v.pausa();
        v.riprendi();
        v.scarta();
    }
    return true;
}
