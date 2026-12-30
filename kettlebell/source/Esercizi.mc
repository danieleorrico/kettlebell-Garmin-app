import Toybox.Lang;

// I 23 esercizi che il profilo FIT di Garmin chiama "kettlebell".
module Es {
    enum {
        SWING, SWING1, SWINGALTO, SWINGSQUAT, STACCO, SUMOSTACCO, STACCO1, MENSOLA,
        GOBLET, SQUAT, SUMOSQUAT, AFFONDI, REMATORE, SPINTA, PANCA, CROCI,
        CURL, STRAPPO, WINDMILL, TWIST, SITUP, GAMBE, CAMMINATA
    }

    const QUANTI = 23;

    const NOMI = [
        "Swing a due mani", "Swing a un braccio", "Swing sopra la testa", "Swing, presa e squat",
        "Stacco", "Stacco sumo", "Stacco a una gamba", "Da terra a mensola",
        "Goblet squat", "Squat", "Sumo squat", "Affondi alternati",
        "Rematore", "Spinta sopra la testa", "Distensioni a terra", "Croci a terra",
        "Curl bicipiti", "Strappo a un braccio", "Windmill", "Russian twist",
        "Sit-up", "Alzate delle gambe", "Camminata overhead"
    ];

    const MUSCOLI = [
        "Glutei, femorali", "Glutei, core", "Glutei, spalle", "Glutei, gambe",
        "Glutei, femorali", "Glutei, adduttori", "Femorali, equilibrio", "Tutto il corpo",
        "Quadricipiti, glutei", "Quadricipiti, glutei", "Adduttori, glutei", "Gambe, glutei",
        "Dorso, bicipiti", "Spalle, tricipiti", "Petto, tricipiti", "Petto, spalle",
        "Bicipiti", "Tutto il corpo", "Obliqui, spalla", "Obliqui",
        "Addome", "Addome basso", "Spalle, core"
    ];

    // Due righe di tecnica per ogni esercizio.
    const TECNICA = [
        ["Spingi con le anche,", "braccia rilassate"],
        ["Spalle parallele al suolo,", "non ruotare il busto"],
        ["Chiudi le costole in alto,", "glutei stretti"],
        ["Lascia girare la palla,", "prendila al petto"],
        ["Schiena lunga, anche", "indietro, spingi a terra"],
        ["Piedi larghi, ginocchia", "in fuori, busto alto"],
        ["Bacino parallelo al suolo,", "schiena lunga"],
        ["Gambe prima, poi porta", "la kettlebell in alto"],
        ["Gomiti dentro le ginocchia,", "petto alto"],
        ["Peso su tutto il piede,", "petto alto"],
        ["Punte in fuori, scendi", "dritto col busto"],
        ["Ginocchio dietro verso", "il suolo, busto alto"],
        ["Tira il gomito verso", "l'anca, schiena ferma"],
        ["Glutei stretti, non", "inarcare la schiena"],
        ["Avambraccio verticale,", "scapole a terra"],
        ["Gomito morbido, scendi", "lento e controllato"],
        ["Gomito fermo al fianco,", "scendi lento"],
        ["Tieni la palla vicina,", "blocca in alto"],
        ["Guarda la kettlebell,", "anca in fuori"],
        ["Ruota le spalle,", "non solo le braccia"],
        ["Kettlebell al petto,", "sali una vertebra alla volta"],
        ["Lombare a terra: se si", "stacca, scendi meno"],
        ["Braccio vicino all'orecchio,", "costole chiuse"]
    ];

    // 1 = si lavora un lato alla volta: le ripetizioni si intendono per lato.
    const LATI = [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 1];

    // Ripetizioni proposte quando l'esercizio entra in una routine personale.
    const RIPETIZIONI = [15, 8, 12, 8, 12, 15, 8, 8, 12, 15, 15, 12, 10, 8, 10, 8, 10, 6, 5, 20, 12, 12, 20];

    function perLato(ex) {
        return LATI[ex] == 1;
    }

    function passi(ex) {
        return ex == CAMMINATA;
    }

    // "15 rip", "8+8 rip", "20+20 passi"
    function testoRip(ex, rip) {
        var t = rip.toString();
        if (perLato(ex)) {
            t = t + "+" + t;
        }
        return t + (passi(ex) ? " passi" : " rip");
    }
}
