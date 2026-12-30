import Toybox.Lang;

// Formati di allenamento.
module Fmt {
    enum { AMRAP, EMOM, TABATA, INTERVALLI, PERTEMPO, SERIE }

    const NOMI = ["AMRAP", "EMOM", "Tabata", "Intervalli", "Per tempo", "Serie"];

    const SPIEGA = [
        "Più giri possibile",
        "Ogni minuto si riparte",
        "20 s lavoro, 10 s pausa",
        "Lavoro e pausa a scelta",
        "Finisci prima che puoi",
        "Serie classiche, recupero"
    ];

    // Valori di partenza: [durata min o giri, secondi 1, secondi 2]
    const BASE = [
        [15, 0, 0],
        [12, 60, 0],
        [4, 20, 10],
        [3, 40, 20],
        [3, 0, 0],
        [3, 60, 0]
    ];

    function aTempo(f) {
        return f == TABATA || f == INTERVALLI;
    }
}

// Una scheda e' un array: [formato, [p0, p1, p2], [[esercizio, ripetizioni], ...]]
module Routine {
    // Da 0 a 9 le routine pronte, da 100 in su quelle personali
    const PERSONALE = 100;
    const QUANTE_MIE = 3;

    const NOMI = [
        "Corpo intero", "Spalle e braccia", "Gambe e glutei", "Core",
        "Motore", "Tabata swing", "Potenza", "Sfida 100 swing",
        "Tecnica di base", "Tutti i 23"
    ];

    function predefinita(id) {
        switch (id) {
            case 0: return [Fmt.AMRAP, [15, 0, 0],
                [[Es.SWING, 15], [Es.GOBLET, 12], [Es.REMATORE, 10], [Es.SPINTA, 8]]];
            case 1: return [Fmt.SERIE, [3, 60, 0],
                [[Es.SPINTA, 8], [Es.REMATORE, 12], [Es.PANCA, 12], [Es.CURL, 10]]];
            case 2: return [Fmt.SERIE, [3, 60, 0],
                [[Es.GOBLET, 15], [Es.STACCO1, 10], [Es.AFFONDI, 16], [Es.SUMOSQUAT, 15]]];
            case 3: return [Fmt.INTERVALLI, [3, 40, 20],
                [[Es.TWIST, 20], [Es.SITUP, 12], [Es.WINDMILL, 5], [Es.GAMBE, 12]]];
            case 4: return [Fmt.EMOM, [12, 60, 0],
                [[Es.SWING, 20], [Es.GOBLET, 12], [Es.SWING1, 8]]];
            case 5: return [Fmt.TABATA, [4, 20, 10],
                [[Es.SWING, 15], [Es.GOBLET, 12]]];
            case 6: return [Fmt.EMOM, [10, 60, 0],
                [[Es.STRAPPO, 6], [Es.SWINGSQUAT, 8]]];
            case 7: return [Fmt.PERTEMPO, [5, 0, 0],
                [[Es.SWING, 20], [Es.AFFONDI, 10]]];
            case 8: return [Fmt.SERIE, [2, 45, 0],
                [[Es.STACCO, 10], [Es.SQUAT, 10], [Es.SWING, 10], [Es.SPINTA, 5], [Es.CAMMINATA, 20]]];
            default: return [Fmt.INTERVALLI, [1, 30, 15], tutti()];
        }
    }

    function tutti() {
        var l = [];
        for (var i = 0; i < Es.QUANTI; i++) {
            l.add([i, Es.RIPETIZIONI[i]]);
        }
        return l;
    }

    function nome(id) {
        return id >= PERSONALE ? "La mia " + (id - PERSONALE + 1) : NOMI[id];
    }

    // Scheda salvata dall'utente, altrimenti quella pronta. Null se una personale non esiste ancora.
    function scheda(id) {
        var s = Memoria.leggi("r" + id, null);
        if (s == null && id < PERSONALE) {
            s = predefinita(id);
        }
        return s;
    }

    function salva(id, s) {
        Memoria.scrivi("r" + id, s);
    }

    function ripristina(id) {
        Memoria.cancella("r" + id);
    }

    // Durata prevista in secondi; 0 se dipende da chi si allena.
    function durata(s) {
        var p = s[1];
        var n = s[2].size();
        if (s[0] == Fmt.AMRAP) {
            return p[0] * 60;
        } else if (s[0] == Fmt.EMOM) {
            return (p[0] * 60 / p[1]) * p[1];
        } else if (Fmt.aTempo(s[0])) {
            return p[0] * n * (p[1] + p[2]) - p[2];
        }
        return 0;
    }

    function riassunto(s) {
        var p = s[1];
        var t = Fmt.NOMI[s[0]];
        if (s[0] == Fmt.AMRAP || s[0] == Fmt.EMOM) {
            t += " " + p[0] + " min";
        } else if (Fmt.aTempo(s[0])) {
            t += " " + p[1] + "/" + p[2] + ", " + Tema.mmss(durata(s) * 1000);
        } else if (s[0] == Fmt.PERTEMPO) {
            t += ", " + p[0] + (p[0] == 1 ? " giro" : " giri");
        } else {
            t += " " + p[0] + "x, rec. " + p[1] + " s";
        }
        return t;
    }
}
