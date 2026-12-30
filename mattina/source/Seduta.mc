import Toybox.Lang;

// Fasi della seduta
enum {
    FASE_SERIE,    // ripetizioni: si va avanti con START
    FASE_PRONTI,   // 5 secondi per mettersi in posizione
    FASE_TEMPO,    // esercizio a tempo
    FASE_RECUPERO,
    FASE_FINE
}

// Avanzamento della scheda, un secondo alla volta. Niente disegno qui.
class Seduta {
    const PRONTI = 5;

    var fase = FASE_FINE;
    var secondi = 0;     // conto alla rovescia della fase
    var reps = 0;        // ripetizioni proposte o corrette a mano
    var fatte = {};      // nome esercizio => ripetizioni di ogni serie

    private var mPassi = [];
    private var mI = 0;

    function initialize(scheda) {
        for (var e = 0; e < scheda.size(); e++) {
            var ex = scheda[e];
            for (var s = 1; s <= ex[:s]; s++) {
                if (ex[:lati] == true) {
                    mPassi.add({:ex => ex, :serie => s, :lato => "sinistra", :pausa => 0});
                    mPassi.add({:ex => ex, :serie => s, :lato => "destra", :pausa => ex[:p]});
                } else {
                    mPassi.add({:ex => ex, :serie => s, :lato => null, :pausa => ex[:p]});
                }
            }
        }
        entra();
    }

    function passo() {
        return mPassi[mI];
    }

    function prossimo() {
        if (mI + 1 < mPassi.size()) {
            return mPassi[mI + 1];
        }
        return null;
    }

    function indice() {
        return mI;
    }

    function totale() {
        return mPassi.size();
    }

    private function entra() {
        if (mI >= mPassi.size()) {
            fase = FASE_FINE;
            return;
        }
        var ex = passo()[:ex];
        if (ex[:t] != null) {
            fase = FASE_PRONTI;
            secondi = PRONTI;
        } else {
            fase = FASE_SERIE;
            reps = ex[:r];
        }
    }

    private function chiudiSerie() {
        var p = passo();
        var pausa = p[:pausa];
        if (p[:ex][:log] == true) {
            var nome = p[:ex][:n];
            if (fatte[nome] == null) {
                fatte[nome] = [];
            }
            fatte[nome].add(reps);
        }
        if (prossimo() == null) {
            fase = FASE_FINE;
        } else if (pausa > 0) {
            fase = FASE_RECUPERO;
            secondi = pausa;
        } else {
            avanti();
        }
    }

    private function avanti() {
        mI += 1;
        entra();
    }

    // START: chiude la serie, oppure salta l'attesa. Torna true se la serie e' finita.
    function premi() {
        if (fase == FASE_SERIE || fase == FASE_TEMPO) {
            chiudiSerie();
            return true;
        }
        if (fase == FASE_PRONTI) {
            fase = FASE_TEMPO;
            secondi = passo()[:ex][:t];
        } else if (fase == FASE_RECUPERO) {
            avanti();
        }
        return false;
    }

    // UP / DOWN: ripetizioni fatte, oppure 15 s di recupero in piu' o in meno
    function correggi(verso) {
        if (fase == FASE_SERIE && passo()[:ex][:log] == true) {
            reps += verso;
            if (reps < 0) {
                reps = 0;
            }
        } else if (fase == FASE_RECUPERO) {
            secondi += verso * 15;
            if (secondi < 1) {
                secondi = 1;
            }
        }
    }

    // Un secondo. Torna 0 = niente, 1 = conto alla rovescia, 2 = si parte, 3 = serie a tempo finita
    function tic() {
        if (fase == FASE_SERIE || fase == FASE_FINE) {
            return 0;
        }
        secondi -= 1;
        if (secondi > 0) {
            return secondi <= 3 ? 1 : 0;
        }
        if (fase == FASE_PRONTI) {
            premi();
            return 2;
        }
        if (fase == FASE_TEMPO) {
            premi();
            return 3;
        }
        premi();
        return 2;
    }
}
