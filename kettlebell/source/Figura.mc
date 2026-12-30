import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Figura articolata: interpola i fotogrammi di Pose, ricava gomiti e ginocchia
// e la disegna. Tutto vettoriale: nessuna immagine in memoria.
class Figura {
    // Lunghezze in unita' (persona in piedi = circa 100)
    const COSCIA = 22.0;
    const STINCO = 22.0;
    const BRACCIO = 15.0;
    const AVAMBR = 14.0;
    const TORSO = 29.0;
    const TESTA = 12.5;
    const SPALLA = 9.5;   // semilarghezza spalle, vista di fronte
    const BACINO = 5.5;

    const PELLE = 0xF0BE96;
    const PELLE2 = 0xB07F5E;
    const MAGLIA = 0x1FB7AA;
    const MAGLIA2 = 0x14857C;
    const SHORT = 0x4B78C8;
    const SHORT2 = 0x33538C;
    const SCARPE = 0xF2F2F2;
    const SCARPE2 = 0xA0A0A0;
    const CAPELLI = 0x6B4632;
    const PALLA = 0xFF7A1A;
    const LUCE = 0xFFB070;
    const FERRO = 0xC4C4C4;
    const SUOLO = 0x4A4A4A;

    var mEx = -1;
    var mFisso;
    var mFoto;
    var mTot = 0;
    var mP;            // valori interpolati
    var mCiclo = 0.0;  // 0..1 posizione nel ciclo

    // Giunti calcolati: [x, y]
    var mAnca = [0.0, 0.0];
    var mCollo = [0.0, 0.0];
    var mTestaP = [0.0, 0.0];
    var mSu = [0.0, 1.0];
    var mSpN = [0.0, 0.0];
    var mSpL = [0.0, 0.0];
    var mGoN = [0.0, 0.0];
    var mGoL = [0.0, 0.0];
    var mMaN = [0.0, 0.0];
    var mMaL = [0.0, 0.0];
    var mAnN = [0.0, 0.0];
    var mAnL = [0.0, 0.0];
    var mGiN = [0.0, 0.0];
    var mGiL = [0.0, 0.0];
    var mPiN = [0.0, 0.0];
    var mPiL = [0.0, 0.0];
    var mKbM = [0.0, 0.0];
    var mKbP = [0.0, 0.0];

    // Ingombro sull'intero ciclo, per centrare e scalare
    var mMinX = 0.0;
    var mMaxX = 0.0;
    var mMaxY = 0.0;

    // Trasformazione corrente
    var mS = 1.0;
    var mOx = 0.0;
    var mOy = 0.0;
    var mDir = 1;

    function initialize(ex) {
        mP = new [16];
        carica(ex);
    }

    function carica(ex) {
        if (ex == mEx) {
            return;
        }
        mEx = ex;
        mFisso = Pose.fisso(ex);
        mFoto = Pose.fotogrammi(ex);
        mTot = 0;
        for (var i = 0; i < mFoto.size(); i++) {
            mTot += durata(i);
        }
        misura();
    }

    function durata(i) {
        return (mFoto[i][15] / 10) * 10;
    }

    function misura() {
        mMinX = 1000.0;
        mMaxX = -1000.0;
        mMaxY = 0.0;
        for (var k = 0; k < 24; k++) {
            calcola(mTot * k / 24);
            ingombro(mTestaP, 9.0);
            ingombro(mKbP, 8.0);
            ingombro(mMaN, 3.0);
            ingombro(mMaL, 3.0);
            ingombro(mGiN, 4.0);
            ingombro(mGiL, 4.0);
            ingombro(mPiN, 8.0);
            ingombro(mPiL, 8.0);
            ingombro(mAnca, 6.0);
        }
        if (mFisso[5] == 1) {
            if (mMaxX < 45.0) {
                mMaxX = 45.0;
            }
        }
    }

    function ingombro(p, r) {
        if (p[0] - r < mMinX) {
            mMinX = p[0] - r;
        }
        if (p[0] + r > mMaxX) {
            mMaxX = p[0] + r;
        }
        if (p[1] + r > mMaxY) {
            mMaxY = p[1] + r;
        }
    }

    // --- Cinematica -------------------------------------------------------

    function calcola(ms) {
        var n = mFoto.size();
        var t = ms % mTot;
        mCiclo = t.toFloat() / mTot;
        var i = 0;
        while (i < n - 1 && t >= durata(i)) {
            t -= durata(i);
            i++;
        }
        var a = mFoto[i];
        var b = mFoto[(i + 1) % n];
        var f = t.toFloat() / durata(i);
        if (f > 1.0) {
            f = 1.0;
        }
        var tipo = a[15] % 10;
        if (tipo == 0) {
            f = (1.0 - Math.cos(f * Math.PI)) / 2.0;
        } else if (tipo == 1) {
            f = f * f * (1.5 - 0.5 * f);
        } else if (tipo == 2) {
            var g = 1.0 - f;
            f = 1.0 - g * g * (1.5 - 0.5 * g);
        }
        for (var j = 0; j < 15; j++) {
            mP[j] = a[j] + (b[j] - a[j]) * f;
        }
        if (mFisso[5] == 3) {
            // passo dell'affondo: il piede che si sposta si stacca da terra
            var alto = 5.0 * Math.sin(f * Math.PI);
            if (b[8] > 10 || a[8] > 10) {
                mP[9] += alto;
            }
            if (b[11] > 10 || a[11] > 10) {
                mP[12] += alto;
            }
        }
        giunti();
    }

    function polare(orig, gradi, lung, out) {
        var r = gradi * Math.PI / 180.0;
        out[0] = orig[0] + lung * Math.sin(r);
        out[1] = orig[1] - lung * Math.cos(r);
    }

    // Articolazione intermedia (gomito o ginocchio) tra p e q.
    function snodo(p, q, l1, l2, segno, out) {
        var dx = q[0] - p[0];
        var dy = q[1] - p[1];
        var d = Math.sqrt(dx * dx + dy * dy);
        if (d < 1.0) {
            d = 1.0;
        }
        if (d > l1 + l2) {
            d = l1 + l2;
        }
        var a = (l1 * l1 - l2 * l2 + d * d) / (2.0 * d);
        var h2 = l1 * l1 - a * a;
        var h = h2 > 0 ? Math.sqrt(h2) : 0.0;
        dx = dx / d;
        dy = dy / d;
        out[0] = p[0] + dx * a - dy * h * segno;
        out[1] = p[1] + dy * a + dx * h * segno;
    }

    function giunti() {
        var fronte = mFisso[0] != 0;
        var r = mP[2] * Math.PI / 180.0;
        var ux = Math.sin(r);
        var uy = Math.cos(r);
        mAnca[0] = mP[0].toFloat();
        mAnca[1] = mP[1].toFloat();
        var lt = TORSO;
        var rt = r;
        if (fronte) {
            lt = TORSO * mP[3] / 100.0;
        } else {
            rt = (mP[2] + mP[3]) * Math.PI / 180.0;
        }
        mCollo[0] = mAnca[0] + ux * lt;
        mCollo[1] = mAnca[1] + uy * lt;
        mSu[0] = Math.sin(rt);
        mSu[1] = Math.cos(rt);
        mTestaP[0] = mCollo[0] + mSu[0] * TESTA;
        mTestaP[1] = mCollo[1] + mSu[1] * TESTA;
        var sp = fronte ? SPALLA : 0.0;
        var ba = fronte ? BACINO : 0.0;
        mSpN[0] = mCollo[0] + uy * sp;
        mSpN[1] = mCollo[1] - ux * sp;
        mSpL[0] = mCollo[0] - uy * sp;
        mSpL[1] = mCollo[1] + ux * sp;
        mAnN[0] = mAnca[0] + ba;
        mAnN[1] = mAnca[1];
        mAnL[0] = mAnca[0] - ba;
        mAnL[1] = mAnca[1];
        var lb = BRACCIO + AVAMBR;
        polare(mSpN, mP[4], lb * mP[5] / 100.0, mMaN);
        polare(mSpL, mP[6], lb * mP[7] / 100.0, mMaL);
        snodo(mSpN, mMaN, BRACCIO, AVAMBR, mFisso[1], mGoN);
        snodo(mSpL, mMaL, BRACCIO, AVAMBR, mFisso[2], mGoL);
        if (mFisso[6] == 1) {
            polare(mAnN, mP[8], (COSCIA + STINCO) * mP[9] / 100.0, mPiN);
            polare(mAnL, mP[11], (COSCIA + STINCO) * mP[12] / 100.0, mPiL);
        } else {
            mPiN[0] = mP[8].toFloat();
            mPiN[1] = mP[9].toFloat();
            mPiL[0] = mP[11].toFloat();
            mPiL[1] = mP[12].toFloat();
        }
        if (mFisso[6] == 2) {
            mGiN[0] = 9.5;
            mGiN[1] = 22.0;
            mGiL[0] = -9.5;
            mGiL[1] = 22.0;
        } else {
            snodo(mAnN, mPiN, COSCIA, STINCO, 1, mGiN);
            snodo(mAnL, mPiL, COSCIA, STINCO, fronte ? -1 : 1, mGiL);
        }
        if (mFisso[3] == 1) {
            mKbM[0] = mMaN[0];
            mKbM[1] = mMaN[1];
        } else {
            mKbM[0] = (mMaN[0] + mMaL[0]) / 2.0;
            mKbM[1] = (mMaN[1] + mMaL[1]) / 2.0;
        }
        polare(mKbM, mP[14], 10.5, mKbP);
    }

    // --- Disegno ----------------------------------------------------------

    function px(x) {
        return Math.round(mOx + mDir * mS * x).toNumber();
    }

    function py(y) {
        return Math.round(mOy - mS * y).toNumber();
    }

    function lar(w) {
        var v = Math.round(mS * w).toNumber();
        return v < 1 ? 1 : v;
    }

    function osso(dc, p, q, w, colore) {
        var x1 = px(p[0]);
        var y1 = py(p[1]);
        var x2 = px(q[0]);
        var y2 = py(q[1]);
        var l = lar(w);
        dc.setColor(colore, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(l);
        dc.drawLine(x1, y1, x2, y2);
        dc.fillCircle(x1, y1, l / 2);
        dc.fillCircle(x2, y2, l / 2);
    }

    function verso(p, q, f) {
        return [p[0] + (q[0] - p[0]) * f, p[1] + (q[1] - p[1]) * f];
    }

    function gamba(dc, anca, gin, piede, gradi, segno, vicina) {
        var pelle = vicina ? PELLE : PELLE2;
        osso(dc, anca, gin, 8.5, pelle);
        osso(dc, gin, piede, 6.5, pelle);
        osso(dc, anca, verso(anca, gin, 0.55), 10.0, vicina ? SHORT : SHORT2);
        // scarpa
        var tacco;
        var punta;
        if (mFisso[0] == 0) {
            var r = gradi * Math.PI / 180.0;
            var c = Math.cos(r);
            var s = Math.sin(r);
            tacco = [piede[0] - 2.0 * c + 1.2 * s, piede[1] - 2.0 * s - 1.2 * c];
            punta = [piede[0] + 7.5 * c + 1.2 * s, piede[1] + 7.5 * s - 1.2 * c];
        } else {
            tacco = [piede[0], piede[1] - 0.8];
            punta = [piede[0] + 3.5 * segno, piede[1] - 1.4];
        }
        osso(dc, tacco, punta, 5.0, vicina ? SCARPE : SCARPE2);
    }

    function braccio(dc, spalla, gomito, mano, vicino) {
        var pelle = vicino ? PELLE : PELLE2;
        osso(dc, spalla, gomito, 6.0, pelle);
        osso(dc, gomito, mano, 5.0, pelle);
        dc.fillCircle(px(mano[0]), py(mano[1]), lar(3.1));
        osso(dc, spalla, verso(spalla, gomito, 0.3), 7.0, vicino ? MAGLIA : MAGLIA2);
    }

    function busto(dc) {
        if (mFisso[0] == 0) {
            osso(dc, mAnca, mCollo, 12.0, MAGLIA);
            osso(dc, mAnca, verso(mAnca, mCollo, 0.12), 12.0, SHORT);
            osso(dc, mCollo, verso(mCollo, mTestaP, 0.6), 5.5, PELLE);
        } else {
            osso(dc, mCollo, verso(mCollo, mTestaP, 0.6), 6.0, PELLE);
            dc.setColor(MAGLIA, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([
                [px(mSpN[0]), py(mSpN[1])],
                [px(mAnca[0] + 7.0), py(mAnca[1] + 1.0)],
                [px(mAnca[0] - 7.0), py(mAnca[1] + 1.0)],
                [px(mSpL[0]), py(mSpL[1])]
            ]);
            osso(dc, mSpN, mSpL, 7.0, MAGLIA);
            osso(dc, [mAnca[0] - 4.0, mAnca[1] + 1.0], [mAnca[0] + 4.0, mAnca[1] + 1.0], 9.0, SHORT);
        }
    }

    function testa(dc) {
        var x = mTestaP[0];
        var y = mTestaP[1];
        dc.setColor(CAPELLI, Graphics.COLOR_TRANSPARENT);
        if (mFisso[0] == 0) {
            // avanti = perpendicolare all'asse della testa
            var ax = mSu[1];
            var ay = -mSu[0];
            dc.fillCircle(px(x - ax * 0.9 + mSu[0] * 1.3), py(y - ay * 0.9 + mSu[1] * 1.3), lar(7.1));
            dc.setColor(PELLE, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(px(x + ax * 1.5 - mSu[0] * 1.0), py(y + ay * 1.5 - mSu[1] * 1.0), lar(6.3));
        } else {
            dc.fillCircle(px(x + mSu[0] * 1.3), py(y + mSu[1] * 1.3), lar(7.5));
            dc.setColor(PELLE, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(px(x - mSu[0] * 1.2), py(y - mSu[1] * 1.2), lar(6.4));
        }
    }

    function kettlebell(dc) {
        var r = mP[14] * Math.PI / 180.0;
        var dx = Math.sin(r);
        var dy = -Math.cos(r);
        var x = px(mKbP[0]);
        var y = py(mKbP[1]);
        dc.setColor(FERRO, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(lar(2.6));
        dc.drawCircle(px(mKbM[0] + dx * 3.2), py(mKbM[1] + dy * 3.2), lar(4.3));
        dc.setColor(PALLA, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, lar(7.3));
        dc.setColor(LUCE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - lar(2.2), y - lar(2.4), lar(1.7));
    }

    function scena(dc) {
        dc.setColor(0x1D1D1D, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(px((mMinX + mMaxX) / 2.0), py(-0.5), lar((mMaxX - mMinX) * 0.42), lar(3.2));
        dc.setColor(SUOLO, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        if (mFisso[5] == 2) {
            // tratti che scorrono all'indietro alla velocita' del piede in appoggio
            for (var i = -2; i <= 2; i++) {
                var x = i * 23.0 - mCiclo * 46.0;
                while (x < -46.0) {
                    x += 92.0;
                }
                if (x > -40.0 && x < 32.0) {
                    dc.drawLine(px(x), py(-1.0), px(x + 10.0), py(-1.0));
                }
            }
        } else {
            dc.drawLine(px(mMinX - 3.0), py(-1.0), px(mMaxX + 3.0), py(-1.0));
        }
        if (mFisso[5] == 1) {
            dc.setColor(0x8A6A4A, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(lar(3.0));
            dc.drawLine(px(23.0), py(72.0), px(45.0), py(72.0));
            dc.drawLine(px(43.5), py(72.0), px(43.5), py(0.0));
        }
    }

    // Persona sdraiata vista dalla testa (croci): sezione del busto, braccia ai lati.
    function sdraiato(dc) {
        osso(dc, [7.0, 6.0], [9.0, 25.0], 8.0, SHORT2);
        osso(dc, [-7.0, 6.0], [-9.0, 25.0], 8.0, SHORT2);
        dc.setColor(MAGLIA, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(px(0.0), py(8.0), lar(12.0), lar(7.0));
        mSpN[1] = 9.0;
        mSpL[1] = 9.0;
        polare(mSpN, mP[4], 29.0 * mP[5] / 100.0, mMaN);
        polare(mSpL, mP[6], 29.0 * mP[7] / 100.0, mMaL);
        snodo(mSpN, mMaN, BRACCIO, AVAMBR, -1, mGoN);
        snodo(mSpL, mMaL, BRACCIO, AVAMBR, 1, mGoL);
        mKbM[0] = mMaN[0];
        mKbM[1] = mMaN[1];
        polare(mKbM, mP[14], 10.5, mKbP);
        braccio(dc, mSpL, mGoL, mMaL, false);
        kettlebell(dc);
        braccio(dc, mSpN, mGoN, mMaN, true);
        dc.setColor(CAPELLI, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px(0.0), py(8.5), lar(7.1));
        dc.setColor(PELLE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px(0.0), py(12.5), lar(3.6));
    }

    // Disegna l'esercizio dentro un riquadro largo w e alto h, col suolo a yb.
    function disegna(dc, cx, yb, w, h, ms, specchio) {
        calcola(ms);
        var larghezza = mMaxX - mMinX;
        var sx = w / (larghezza + 2.0);
        var sy = h / (mMaxY + 2.0);
        mS = sx < sy ? sx : sy;
        var tetto = h / 104.0;
        if (mS > tetto * 1.45) {
            mS = tetto * 1.45;
        }
        mDir = specchio ? -1 : 1;
        mOx = cx - mDir * mS * (mMinX + mMaxX) / 2.0;
        mOy = yb.toFloat();
        scena(dc);
        if (mFisso[0] == 2) {
            sdraiato(dc);
            return;
        }
        var ordine = mFisso[4];
        if (mFisso[0] == 0) {
            braccio(dc, mSpL, mGoL, mMaL, false);
            gamba(dc, mAnL, mGiL, mPiL, mP[13], -1, false);
            if (ordine == 1) {
                busto(dc);
                testa(dc);
                kettlebell(dc);
                braccio(dc, mSpN, mGoN, mMaN, true);
                gamba(dc, mAnN, mGiN, mPiN, mP[10], 1, true);
            } else {
                gamba(dc, mAnN, mGiN, mPiN, mP[10], 1, true);
                busto(dc);
                testa(dc);
                if (ordine == 2) {
                    kettlebell(dc);
                }
                braccio(dc, mSpN, mGoN, mMaN, true);
                if (ordine == 0) {
                    kettlebell(dc);
                    presa(dc);
                }
            }
        } else {
            if (mFisso[6] == 2) {
                busto(dc);
                testa(dc);
                gamba(dc, mAnL, mGiL, mPiL, 0, -1, true);
                gamba(dc, mAnN, mGiN, mPiN, 0, 1, true);
                braccio(dc, mSpL, mGoL, mMaL, true);
                braccio(dc, mSpN, mGoN, mMaN, true);
                kettlebell(dc);
                presa(dc);
                return;
            }
            gamba(dc, mAnL, mGiL, mPiL, 0, -1, true);
            gamba(dc, mAnN, mGiN, mPiN, 0, 1, true);
            if (ordine == 2) {
                kettlebell(dc);
            }
            busto(dc);
            testa(dc);
            braccio(dc, mSpL, mGoL, mMaL, true);
            braccio(dc, mSpN, mGoN, mMaN, true);
            if (ordine == 0) {
                kettlebell(dc);
                presa(dc);
            }
        }
    }

    // Mani sopra il manico
    function presa(dc) {
        dc.setColor(PELLE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px(mMaN[0]), py(mMaN[1]), lar(3.0));
        if (mFisso[3] == 0) {
            dc.fillCircle(px(mMaL[0]), py(mMaL[1]), lar(3.0));
        }
    }
}
