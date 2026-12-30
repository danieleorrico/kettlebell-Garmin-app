import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Colori e caratteri usati in tutta l'app.
module Tema {
    const SFONDO = 0x000000;
    const TESTO = 0xFFFFFF;
    const GRIGIO = 0xA8A8A8;
    const TRACCIA = 0x2B2B2B;
    const ARANCIO = 0xFF7A1A;   // lavoro
    const AZZURRO = 0x35B8FF;   // recupero
    const GIALLO = 0xFFD23C;    // pronti
    const VERDE = 0x4CD964;     // fine
    const ROSSO = 0xFF4D4D;

    const TRASP = Graphics.COLOR_TRANSPARENT;
    const CC = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const SC = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

    var mCache = {};

    // Carattere scalabile del 965; se manca si usa quello di sistema piu' vicino.
    function font(px) {
        var f = mCache.get(px);
        if (f == null) {
            if (Graphics has :getVectorFont) {
                // Garmin intende l'altezza della riga, qui px e' il corpo del carattere: rapporto 1,18
                f = Graphics.getVectorFont({:face => ["RobotoCondensedBold", "RobotoRegular"], :size => px * 118 / 100});
            }
            if (f == null) {
                f = riserva(px);
            }
            mCache.put(px, f);
        }
        return f;
    }

    function riserva(px) {
        if (px < 40) {
            return Graphics.FONT_XTINY;
        } else if (px < 50) {
            return Graphics.FONT_TINY;
        } else if (px < 66) {
            return Graphics.FONT_MEDIUM;
        } else if (px < 84) {
            return Graphics.FONT_LARGE;
        }
        return Graphics.FONT_NUMBER_MILD;
    }

    // Larghezza utile dentro l'anello alla quota y, per un testo alto px.
    function corda(dc, y, px) {
        var c = dc.getWidth() / 2;
        var d = y > c ? y - c : c - y;
        d += px * 2 / 5;
        var r = c - 16;
        return d < r ? (2 * Math.sqrt(r * r - d * d)).toNumber() : 0;
    }

    // Scrive centrato, riducendo il carattere finche' il testo non sta nella larghezza.
    function scrivi(dc, x, y, testo, px, colore, larghezza) {
        var f = font(px);
        if (x == dc.getWidth() / 2) {
            var utile = corda(dc, y, px);
            if (utile < larghezza) {
                larghezza = utile;
            }
        }
        while (px > 22 && dc.getTextWidthInPixels(testo, f) > larghezza) {
            px -= 2;
            f = font(px);
        }
        dc.setColor(colore, TRASP);
        dc.drawText(x, y, f, testo, CC);
        return f;
    }

    function pulisci(dc) {
        dc.setColor(TESTO, SFONDO);
        dc.clear();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
    }

    // Anello sul bordo: frazione da 0 a 1, in senso orario dalle ore 12.
    function anello(dc, frazione, colore) {
        var c = dc.getWidth() / 2;
        dc.setPenWidth(11);
        dc.setColor(TRACCIA, TRASP);
        dc.drawCircle(c, c, c - 7);
        if (frazione <= 0) {
            return;
        }
        dc.setColor(colore, TRASP);
        var gradi = (frazione * 360).toNumber();
        if (gradi >= 360) {
            dc.drawCircle(c, c, c - 7);
        } else if (gradi >= 1) {
            var fine = 90 - gradi;
            if (fine < 0) {
                fine += 360;
            }
            dc.drawArc(c, c, c - 7, Graphics.ARC_CLOCKWISE, 90, fine);
        }
    }

    // Trattino accanto al tasto START (in alto a destra).
    function segnaStart(dc, colore) {
        var c = dc.getWidth() / 2;
        dc.setPenWidth(9);
        dc.setColor(colore, TRASP);
        dc.drawArc(c, c, c - 6, Graphics.ARC_COUNTER_CLOCKWISE, 22, 38);
    }

    // Kettlebell stilizzata; r = raggio della palla in pixel, (x, y) = centro della palla.
    function kettlebell(dc, x, y, r, colore) {
        var manico = (r * 0.62).toNumber();
        var penna = (r * 0.34).toNumber();
        if (penna < 2) {
            penna = 2;
        }
        dc.setColor(colore, TRASP);
        dc.setPenWidth(penna);
        dc.drawCircle(x, y - (r * 1.12).toNumber(), manico);
        dc.fillCircle(x, y, r);
        dc.fillRectangle(x - (r * 0.5).toNumber(), y + (r * 0.6).toNumber(), (r * 1.0).toNumber(), (r * 0.42).toNumber());
    }

    function mmss(ms) {
        var s = ms / 1000;
        if (s < 0) {
            s = 0;
        }
        if (s >= 3600) {
            return (s / 3600).toString() + ":" + ((s % 3600) / 60).format("%02d") + ":" + (s % 60).format("%02d");
        }
        return (s / 60).toString() + ":" + (s % 60).format("%02d");
    }
}
