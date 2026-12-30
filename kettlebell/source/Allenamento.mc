import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Attention;
import Toybox.FitContributor;
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

// Tiene insieme cronometro, registrazione dell'attivita', suoni e vibrazioni.
class Allenamento {
    var motore;
    var nome;
    var figura;
    var concluso = false;      // salvato o eliminato

    var mSessione = null;
    var mTimer;
    var mAnimato;
    var mGiri = 0;
    var mPeriodo = 0;
    var mCampoEs = null;
    var mCampoRip = null;
    var mCampoKg = null;
    var mCampoGiri = null;
    var mCampoTot = null;
    var mCampoVol = null;
    var mVoce = null;
    var mCompleto = false;     // l'ultimo giro contiene una serie finita

    function initialize(id, scheda) {
        nome = Routine.nome(id);
        motore = new Motore(scheda, System.getTimer(), 10000);
        figura = new Figura(motore.es());
        mAnimato = Memoria.attiva("animazioni");
        mTimer = new Timer.Timer();
    }

    function avviaTimer() {
        mPeriodo = mAnimato ? Ritmo.periodo() : 250;
        mTimer.start(method(:onTimer), mPeriodo, true);
    }

    function fermaTimer() {
        mTimer.stop();
    }

    // Millisecondi da passare alla figura
    function tempoFigura() {
        return mAnimato && !motore.pausa ? System.getTimer() : 700;
    }

    function onTimer() as Void {
        if (concluso) {
            return;
        }
        motore.aggiorna(System.getTimer());
        smaltisci();
        var p = Ritmo.periodo();
        if (mAnimato && (p > mPeriodo + 15 || p < mPeriodo - 15)) {
            avviaTimer();
        }
        mGiri++;
        // a schermo fermo (pausa o fine) basta un aggiornamento ogni tanto
        if ((!motore.pausa && motore.fase != Fase.FINE) || mGiri % 8 == 0) {
            WatchUi.requestUpdate();
        }
    }

    // --- Comandi ---------------------------------------------------------

    function fatto() {
        var ora = System.getTimer();
        var ok = motore.fatto(ora);
        smaltisci();
        WatchUi.requestUpdate();
        return ok;
    }

    function salta() {
        motore.salta(System.getTimer());
        smaltisci();
    }

    function annulla() {
        motore.annulla(System.getTimer());
        smaltisci();
    }

    function pausa() {
        if (motore.fase == Fase.FINE || motore.pausa) {
            return;
        }
        motore.metti(System.getTimer());
        smaltisci();
        if (motore.pausa && mSessione != null && mSessione.isRecording()) {
            mSessione.stop();
        }
    }

    function riprendi() {
        if (!motore.pausa) {
            return;
        }
        motore.riprendi(System.getTimer());
        if (mSessione != null && !mSessione.isRecording()) {
            mSessione.start();
        }
    }

    function termina() {
        motore.interrompi();
        chiudiRegistrazione();
    }

    // --- Eventi del motore -----------------------------------------------

    function smaltisci() {
        while (motore.eventi.size() > 0) {
            var lista = motore.eventi;
            motore.eventi = [];
            for (var i = 0; i < lista.size(); i++) {
                // l'ultima serie non apre un nuovo giro: lo chiude la fine della registrazione
                var finale = i + 1 < lista.size() && lista[i + 1][0] == :fine;
                gestisci(lista[i][0], lista[i][1], finale);
            }
        }
    }

    function gestisci(tipo, dati, finale) {
        if (tipo == :lavoro) {
            avviaRegistrazione();
            figura.carica(motore.es());
            avvisa(Attention.TONE_START, 100, 450);
        } else if (tipo == :recupero) {
            figura.carica(motore.prossimo()[0]);
            avvisa(Attention.TONE_LAP, 70, 250);
        } else if (tipo == :serie) {
            segnaGiro(Es.NOMI[dati[0]], dati[1], dati[2], !finale);
            mCompleto = finale;
        } else if (tipo == :finePausa) {
            segnaGiro("Recupero", 0, 0, true);
        } else if (tipo == :saltato) {
            segnaGiro("Saltato", 0, 0, true);
        } else if (tipo == :bip) {
            avvisa(Attention.TONE_KEY, 50, 80);
        } else if (tipo == :meta) {
            avvisa(Attention.TONE_ALERT_HI, 100, 700);
        } else if (tipo == :fine) {
            avvisa(Attention.TONE_SUCCESS, 100, 1200);
            chiudiRegistrazione();
        }
    }

    function avvisa(tono, forza, durata) {
        if ((Attention has :vibrate) && Memoria.attiva("vibrazione")) {
            Attention.vibrate([new Attention.VibeProfile(forza, durata)]);
        }
        if ((Attention has :playTone) && Memoria.attiva("suoni")) {
            Attention.playTone(tono);
        }
        if ((Attention has :backlight) && durata > 100) {
            try {
                Attention.backlight(true);
            } catch (e) {
                // lo schermo e' gia' acceso da troppo: decide l'orologio
            }
        }
    }

    // --- Registrazione FIT -----------------------------------------------

    function avviaRegistrazione() {
        if (mSessione != null) {
            return;
        }
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        var sport = Activity.SPORT_TRAINING;
        var sotto = Activity.SUB_SPORT_STRENGTH_TRAINING;
        if ((Activity has :SPORT_HIIT) && motore.formato != Fmt.SERIE) {
            sport = Activity.SPORT_HIIT;
            sotto = Activity.SUB_SPORT_HIIT;
            if (motore.formato == Fmt.AMRAP) {
                sotto = Activity.SUB_SPORT_AMRAP;
            } else if (motore.formato == Fmt.EMOM) {
                sotto = Activity.SUB_SPORT_EMOM;
            } else if (motore.formato == Fmt.TABATA) {
                sotto = Activity.SUB_SPORT_TABATA;
            }
        }
        mSessione = ActivityRecording.createSession({:name => "Kettlebell", :sport => sport, :subSport => sotto});
        mCampoEs = mSessione.createField("esercizio", 0, FitContributor.DATA_TYPE_STRING,
            {:mesgType => FitContributor.MESG_TYPE_LAP, :count => 26});
        mCampoRip = mSessione.createField("ripetizioni", 1, FitContributor.DATA_TYPE_UINT16,
            {:mesgType => FitContributor.MESG_TYPE_LAP, :units => "rip"});
        mCampoKg = mSessione.createField("peso", 2, FitContributor.DATA_TYPE_UINT16,
            {:mesgType => FitContributor.MESG_TYPE_LAP, :units => "kg"});
        mCampoGiri = mSessione.createField("giri", 3, FitContributor.DATA_TYPE_UINT16,
            {:mesgType => FitContributor.MESG_TYPE_SESSION, :units => "giri"});
        mCampoTot = mSessione.createField("ripetizioni_totali", 4, FitContributor.DATA_TYPE_UINT16,
            {:mesgType => FitContributor.MESG_TYPE_SESSION, :units => "rip"});
        mCampoVol = mSessione.createField("volume", 5, FitContributor.DATA_TYPE_UINT16,
            {:mesgType => FitContributor.MESG_TYPE_SESSION, :units => "kg"});
        mCampoEs.setData("");
        mCampoRip.setData(0);
        mCampoKg.setData(0);
        mSessione.start();
    }

    function segnaGiro(testo, rip, kg, chiude) {
        if (mSessione == null) {
            return;
        }
        mCampoEs.setData(testo);
        mCampoRip.setData(rip);
        mCampoKg.setData(kg);
        if (chiude && mSessione.isRecording()) {
            mSessione.addLap();
        }
    }

    function chiudiRegistrazione() {
        if (mSessione == null || mVoce != null) {
            return;
        }
        if (!mCompleto) {
            segnaGiro("Incompleto", 0, 0, false);
        }
        mCampoGiri.setData(motore.giriFatti);
        mCampoTot.setData(motore.ripTot);
        mCampoVol.setData(motore.volume);
        var fc = 0;
        var info = Activity.getActivityInfo();
        if (info != null && info.averageHeartRate != null) {
            fc = info.averageHeartRate;
        }
        var resto = motore.formato == Fmt.AMRAP ? motore.indice : 0;
        mVoce = [Time.now().value(), nome, motore.formato, motore.trascorso(0) / 1000,
            motore.giriFatti, resto, motore.ripTot, motore.volume, fc, motore.par[0]];
        if (mSessione.isRecording()) {
            mSessione.stop();
        }
    }

    function voce() {
        return mVoce;
    }

    function frequenza() {
        var info = Activity.getActivityInfo();
        return info == null ? null : info.currentHeartRate;
    }

    function salva() {
        if (concluso) {
            return;
        }
        fermaTimer();
        concluso = true;
        if (mSessione != null) {
            mSessione.save();
            mSessione = null;
            Memoria.aggiungiStorico(mVoce);
        }
    }

    function elimina() {
        if (concluso) {
            return;
        }
        fermaTimer();
        concluso = true;
        if (mSessione != null) {
            if (mSessione.isRecording()) {
                mSessione.stop();
            }
            mSessione.discard();
            mSessione = null;
        }
    }

    // L'app si chiude di colpo: meglio salvare che perdere l'allenamento.
    function emergenza() {
        if (!concluso && mSessione != null) {
            termina();
            salva();
        }
    }
}
