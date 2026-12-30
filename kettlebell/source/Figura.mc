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
    const TESTA = 11.6;
    const DISTKB = 9.2;   // dal manico al centro della palla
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
    const TAPPETO = 0x2A3A4A;

    var mEx = -1;
    var mFisso;
    var mFoto;
    var mVel;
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
    var mKs = 1.0;     // ingrandimento della palla nella vista dall'alto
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
        tangenti();
        misura();
    }

    // Velocita' di ogni valore in ogni fotogramma chiave: zero dove ci si ferma, altrimenti
    // la media tra prima e dopo. Cosi' il movimento passa dai fotogrammi senza scatti.
    function tangenti() {
        var n = mFoto.size();
        mVel = new [n];
        for (var i = 0; i < n; i++) {
            var v = new [15];
            var prima = mFoto[(i + n - 1) % n];
            var qui = mFoto[i];
            var dopo = mFoto[(i + 1) % n];
            var arriva = prima[15] % 10;
            var parte = qui[15] % 10;
            var mosso = (arriva == 1 || arriva == 3) && parte >= 2;
            var t1 = durata((i + n - 1) % n).toFloat();
            var t2 = durata(i).toFloat();
            for (var j = 0; j < 15; j++) {
                v[j] = 0.0;
                if (mosso) {
                    var d1 = (qui[j] - prima[j]) / t1;
                    var d2 = (dopo[j] - qui[j]) / t2;
                    if (d1 * d2 > 0) {
                        v[j] = 3.0 * (t1 + t2) / ((2.0 * t2 + t1) / d1 + (t2 + 2.0 * t1) / d2);
                    }
                }
            }
            mVel[i] = v;
        }
    }

    function durata(i) {
        return (mFoto[i][15] / 10) * 10;
    }

    function misura() {
        if (mFisso[0] == 2) {
            // riquadro fisso: tappetino e braccio aperto
            mMinX = -31.0;
            mMaxX = 55.0;
            mMaxY = 100.0;
            return;
        }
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
        if (mFisso[3] == 1) {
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
        var va = mVel[i];
        var vb = mVel[(i + 1) % n];
        var g = 1.0 - f;
        var hb = f * f * (3.0 - 2.0 * f);
        var ka = f * g * g * durata(i);
        var kb = f * f * g * durata(i);
        for (var j = 0; j < 15; j++) {
            mP[j] = a[j] + (b[j] - a[j]) * hb + va[j] * ka - vb[j] * kb;
        }
        if (mFisso[3] == 3) {
            // passo dell'affondo: il piede che si sposta si stacca da terra
            var alto = 5.0 * Math.sin(f * Math.PI);
            if (a[8] != b[8]) {
                if (a[8] + b[8] > 0) {
                    mP[9] = mP[9] + alto;
                } else {
                    mP[12] = mP[12] + alto;
                }
            }
        }
        giunti();
    }

    function polare(orig, gradi, lung, out) {
        var r = gradi * Math.PI / 180.0;
        out[0] = orig[0] + lung * Math.sin(r);
        out[1] = orig[1] - lung * Math.cos(r);
    }

    // Ginocchio tra anca p e caviglia q, piegato in avanti.
    function ginocchio(p, q, out) {
        var dx = q[0] - p[0];
        var dy = q[1] - p[1];
        var d = Math.sqrt(dx * dx + dy * dy);
        if (d < 1.0) {
            d = 1.0;
        }
        if (d > COSCIA + STINCO) {
            d = COSCIA + STINCO;
        }
        var h2 = COSCIA * COSCIA - d * d / 4.0;
        // il +2 ammorbidisce l'arrivo a gamba tesa, dove il ginocchio altrimenti scatterebbe
        var h = h2 > 0 ? Math.sqrt(h2 + 2.0) - 1.414 : 0.0;
        dx = dx / d;
        dy = dy / d;
        out[0] = p[0] + dx * d / 2.0 - dy * h;
        out[1] = p[1] + dy * d / 2.0 + dx * h;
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
        var scala = 1.0;
        if (mFisso[0] == 1) {
            lt = TORSO * mP[3] / 100.0;
        } else if (mFisso[0] == 2) {
            scala = mP[3] / 100.0;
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
        polare(mSpN, mP[4], BRACCIO * scala, mGoN);
        polare(mGoN, mP[5], AVAMBR * scala, mMaN);
        polare(mSpL, mP[6], BRACCIO, mGoL);
        polare(mGoL, mP[7], AVAMBR, mMaL);

        var gambe = mFisso[4];
        if (gambe == 1 || gambe == 3) {
            polare(mAnN, mP[8], (COSCIA + STINCO) * mP[9] / 100.0, mPiN);
        } else {
            mPiN[0] = mP[8].toFloat();
            mPiN[1] = mP[9].toFloat();
        }
        if (gambe == 1) {
            polare(mAnL, mP[11], (COSCIA + STINCO) * mP[12] / 100.0, mPiL);
        } else {
            mPiL[0] = mP[11].toFloat();
            mPiL[1] = mP[12].toFloat();
        }
        if (fronte) {
            // di fronte le cosce vengono verso chi guarda: il ginocchio e' dato, non calcolato
            mGiN[0] = mP[10].toFloat();
            mGiN[1] = 25.0;
            mGiL[0] = mP[13].toFloat();
            mGiL[1] = 25.0;
        } else {
            ginocchio(mAnN, mPiN, mGiN);
            ginocchio(mAnL, mPiL, mGiL);
        }
        if (mFisso[1] == 1) {
            mKbM[0] = mMaN[0];
            mKbM[1] = mMaN[1];
        } else {
            mKbM[0] = (mMaN[0] + mMaL[0]) / 2.0;
            mKbM[1] = (mMaN[1] + mMaL[1]) / 2.0;
        }
        // dall'alto la palla si avvicina a chi guarda quando il braccio sale
        mKs = 1.0 + (1.0 - scala) * 0.2;
        polare(mKbM, mP[14], DISTKB * (scala > 0.3 ? scala : 0.3), mKbP);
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

    function cerchio(dc, p, r) {
        dc.fillCircle(px(p[0]), py(p[1]), lar(r));
    }

    // Segmento del corpo: largo w1 in p e w2 in q, con le estremita' tonde.
    function osso(dc, p, q, w1, w2, colore) {
        dc.setColor(colore, Graphics.COLOR_TRANSPARENT);
        var dx = q[0] - p[0];
        var dy = q[1] - p[1];
        var d = Math.sqrt(dx * dx + dy * dy);
        if (d > 0.5) {
            var nx = -dy / d / 2.0;
            var ny = dx / d / 2.0;
            dc.fillPolygon([
                [px(p[0] + nx * w1), py(p[1] + ny * w1)],
                [px(q[0] + nx * w2), py(q[1] + ny * w2)],
                [px(q[0] - nx * w2), py(q[1] - ny * w2)],
                [px(p[0] - nx * w1), py(p[1] - ny * w1)]
            ]);
        }
        cerchio(dc, p, w1 / 2.0);
        cerchio(dc, q, w2 / 2.0);
    }

    function verso(p, q, f) {
        return [p[0] + (q[0] - p[0]) * f, p[1] + (q[1] - p[1]) * f];
    }

    function gamba(dc, anca, gin, piede, gradi, segno, vicina) {
        var pelle = vicina ? PELLE : PELLE2;
        var seduto = mFisso[4] == 2;
        if (!seduto) {
            osso(dc, gin, piede, 6.8, 4.4, pelle);
        }
        osso(dc, anca, gin, 10.0, 7.0, pelle);
        osso(dc, anca, verso(anca, gin, 0.6), 10.8, 9.2, vicina ? SHORT : SHORT2);
        if (seduto) {
            // seduto di fronte: gli stinchi sono davanti alle cosce
            osso(dc, gin, piede, 7.4, 4.8, pelle);
        }
        // scarpa
        var tacco;
        var punta;
        if (mFisso[0] == 0) {
            var r = gradi * Math.PI / 180.0;
            var c = Math.cos(r);
            var s = Math.sin(r);
            tacco = [piede[0] - 1.8 * c + 1.6 * s, piede[1] - 1.8 * s - 1.6 * c];
            punta = [piede[0] + 7.5 * c + 2.0 * s, piede[1] + 7.5 * s - 2.0 * c];
        } else {
            tacco = [piede[0], piede[1] - 1.0];
            punta = [piede[0] + 3.0 * segno, piede[1] - 1.6];
        }
        osso(dc, tacco, punta, 5.0, 4.0, vicina ? SCARPE : SCARPE2);
    }

    function braccio(dc, spalla, gomito, mano, vicino) {
        var pelle = vicino ? PELLE : PELLE2;
        osso(dc, spalla, gomito, 6.4, 5.0, pelle);
        osso(dc, gomito, mano, 5.0, 3.8, pelle);
        cerchio(dc, mano, 2.8);
        osso(dc, spalla, verso(spalla, gomito, 0.42), 7.4, 6.8, vicino ? MAGLIA : MAGLIA2);
    }

    function busto(dc) {
        if (mFisso[0] == 0) {
            osso(dc, mCollo, verso(mCollo, mTestaP, 0.6), 5.4, 4.8, PELLE);
            var vita = verso(mAnca, mCollo, 0.35);
            osso(dc, vita, verso(mAnca, mCollo, 0.84), 9.6, 12.4, MAGLIA);
            osso(dc, mAnca, vita, 11.0, 9.6, MAGLIA);
            osso(dc, mAnca, verso(mAnca, mCollo, 0.1), 11.2, 10.8, SHORT);
        } else {
            osso(dc, mCollo, verso(mCollo, mTestaP, 0.6), 5.6, 5.0, PELLE);
            var bx = mSpN[0] - mSpL[0];
            var by = mSpN[1] - mSpL[1];
            dc.setColor(MAGLIA, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([
                [px(mSpN[0]), py(mSpN[1] + 2.0)],
                [px(mSpN[0] - bx * 0.08), py(mSpN[1] - by * 0.08 - 9.0)],
                [px(mAnca[0] + 6.6), py(mAnca[1] + 1.0)],
                [px(mAnca[0] - 6.6), py(mAnca[1] + 1.0)],
                [px(mSpL[0] + bx * 0.08), py(mSpL[1] + by * 0.08 - 9.0)],
                [px(mSpL[0]), py(mSpL[1] + 2.0)]
            ]);
            osso(dc, mSpN, mSpL, 6.4, 6.4, MAGLIA);
            osso(dc, [mAnca[0] - 3.4, mAnca[1] + 1.0], [mAnca[0] + 3.4, mAnca[1] + 1.0], 8.4, 8.4, SHORT);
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
            cerchio(dc, [x - ax * 0.9 + mSu[0] * 1.2, y - ay * 0.9 + mSu[1] * 1.2], 6.5);
            dc.setColor(PELLE, Graphics.COLOR_TRANSPARENT);
            cerchio(dc, [x + ax * 1.2 - mSu[0] * 0.9, y + ay * 1.2 - mSu[1] * 0.9], 5.7);
            cerchio(dc, [x + ax * 6.6 - mSu[0] * 0.8, y + ay * 6.6 - mSu[1] * 0.8], 1.3);
        } else {
            cerchio(dc, [x + mSu[0] * 1.2, y + mSu[1] * 1.2], 6.7);
            dc.setColor(PELLE, Graphics.COLOR_TRANSPARENT);
            cerchio(dc, [x - mSu[0] * 1.0, y - mSu[1] * 1.0], 5.8);
        }
    }

    function kettlebell(dc) {
        var r = mP[14] * Math.PI / 180.0;
        var dx = Math.sin(r);
        var dy = -Math.cos(r);
        var x = px(mKbP[0]);
        var y = py(mKbP[1]);
        dc.setColor(FERRO, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(lar(2.3 * mKs));
        dc.drawCircle(px(mKbM[0] + dx * 3.0), py(mKbM[1] + dy * 3.0), lar(4.0 * mKs));
        dc.setColor(PALLA, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, lar(6.4 * mKs));
        dc.setColor(LUCE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - lar(2.0), y - lar(2.2), lar(1.5));
    }

    function scena(dc) {
        if (mFisso[0] == 2) {
            // tappetino visto dall'alto
            var xa = px(-17.0);
            var xb = px(17.0);
            if (xa > xb) {
                var scambio = xa;
                xa = xb;
                xb = scambio;
            }
            dc.setColor(TAPPETO, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(xa, py(100.0), xb - xa, py(1.0) - py(100.0), lar(4.0));
            return;
        }
        dc.setColor(0x1D1D1D, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(px((mMinX + mMaxX) / 2.0), py(-0.5), lar((mMaxX - mMinX) * 0.42), lar(3.0));
        dc.setColor(SUOLO, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        if (mFisso[3] == 2) {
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
        if (mFisso[3] == 1) {
            dc.setColor(0x8A6A4A, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(lar(3.0));
            dc.drawLine(px(24.0), py(74.5), px(45.0), py(74.5));
            dc.drawLine(px(43.5), py(74.5), px(43.5), py(0.0));
        }
    }

    // Mani sopra il manico
    function mani(dc) {
        dc.setColor(PELLE, Graphics.COLOR_TRANSPARENT);
        cerchio(dc, mMaN, 2.8);
        if (mFisso[1] == 0) {
            cerchio(dc, mMaL, 2.8);
        }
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
        var ordine = mFisso[2];
        if (mFisso[0] == 0) {
            // tra le gambe la kettlebell sta dietro alla gamba vicina, sopra l'anca torna davanti
            if (ordine == 1 && mKbP[1] < mAnca[1]) {
                gamba(dc, mAnL, mGiL, mPiL, mP[13], -1, false);
                braccio(dc, mSpL, mGoL, mMaL, false);
                busto(dc);
                testa(dc);
                kettlebell(dc);
                braccio(dc, mSpN, mGoN, mMaN, true);
                gamba(dc, mAnN, mGiN, mPiN, mP[10], 1, true);
                return;
            }
            braccio(dc, mSpL, mGoL, mMaL, false);
            gamba(dc, mAnL, mGiL, mPiL, mP[13], -1, false);
            gamba(dc, mAnN, mGiN, mPiN, mP[10], 1, true);
            busto(dc);
            testa(dc);
        } else if (mFisso[4] == 2) {
            busto(dc);
            testa(dc);
            gamba(dc, mAnL, mGiL, mPiL, 0, -1, true);
            gamba(dc, mAnN, mGiN, mPiN, 0, 1, true);
            braccio(dc, mSpL, mGoL, mMaL, true);
        } else {
            gamba(dc, mAnL, mGiL, mPiL, 0, -1, true);
            gamba(dc, mAnN, mGiN, mPiN, 0, 1, true);
            busto(dc);
            testa(dc);
            braccio(dc, mSpL, mGoL, mMaL, true);
        }
        if (ordine == 2) {
            kettlebell(dc);
        }
        braccio(dc, mSpN, mGoN, mMaN, true);
        if (ordine != 2) {
            kettlebell(dc);
            mani(dc);
        }
    }
}
