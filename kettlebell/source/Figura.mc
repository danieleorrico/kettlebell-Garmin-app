import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Animazione di un esercizio: fotogrammi gia' pronti, ricavati da un corpo umano 3D.
// Le immagini restano nella memoria grafica dell'orologio, che le libera e le ricarica da sola.
class Figura {
    var mEx = -1;
    var mImmagini;
    var mTempi;
    var mPronte;
    var mTot = 0;       // durata del ciclo in millisecondi

    function initialize(ex) {
        carica(ex);
    }

    function carica(ex) {
        if (ex == mEx) {
            return;
        }
        mEx = ex;
        mImmagini = Fotogrammi.immagini(ex);
        mTempi = Fotogrammi.tempi(ex);
        mPronte = new [mImmagini.size()];
        mTot = mTempi[mTempi.size() - 1];
    }

    // Quale fotogramma si vede all'istante ms
    function indice(ms) {
        var t = ms % mTot;
        var i = 0;
        while (i < mTempi.size() - 2 && t >= mTempi[i + 1]) {
            i += 2;
        }
        return mTempi[i];
    }

    function immagine(i) {
        if (mPronte[i] == null) {
            mPronte[i] = WatchUi.loadResource(mImmagini[i]);
        }
        return mPronte[i];
    }

    // Disegna l'esercizio centrato in cx, con il pavimento che finisce a yb.
    // specchio: stesso movimento con l'altro lato del corpo.
    function disegna(dc, cx, yb, ms, specchio) {
        var img = immagine(indice(ms));
        var x = cx - img.getWidth() / 2;
        var y = yb - img.getHeight();
        if (specchio && (dc has :drawBitmap2) && (Graphics has :AffineTransform)) {
            var t = new Graphics.AffineTransform();
            t.translate(img.getWidth().toFloat(), 0.0);
            t.scale(-1.0, 1.0);
            dc.drawBitmap2(x, y, img, {:transform => t});
            return;
        }
        dc.drawBitmap(x, y, img);
    }
}
