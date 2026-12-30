import Toybox.Lang;

// Tutti i calcoli della gara, separati dal disegno.
class RaceCalc {
    // Finestra per il passo recente: un campione ogni 10 s, 30 campioni = 5 minuti
    const SAMPLE_S = 10;
    const SAMPLES = 30;
    const HR_WINDOW = 10;

    // Impostazioni
    var goal = 12600;
    var official = 42195.0f; // metri ufficiali: 42195 o 21097,5
    var total = 42448.0f;    // metri che segnera' l'orologio, margine GPS compreso
    var caps = [0, 0, 0];
    var ends = [10, 30];
    var gelFirst = 2700;
    var gelEvery = 2700;
    var gelCarbs = 45;

    // Risultati
    var elapsed = 0;
    var dist = 0.0f;
    var hr = null;
    var hrAvg = null;
    var cap = 0;
    var projected = null;
    var gap = null;
    var gelCount = 0;
    var gelIn = null;
    var carbsPerHour = null;

    private var mTimes = [];
    private var mDists = [];
    private var mHr = [];
    private var mLastSample = -100;

    function initialize() {
    }

    function reset() {
        mTimes = [];
        mDists = [];
        mHr = [];
        mLastSample = -100;
        elapsed = 0;
        dist = 0.0f;
        projected = null;
        gap = null;
        gelCount = 0;
        gelIn = null;
        carbsPerHour = null;
    }

    // elapsedS: secondi dal via, pause comprese (come il cronometro di gara)
    function update(elapsedS, distM, heartRate) {
        elapsed = elapsedS;
        dist = distM;
        updateHr(heartRate);
        cap = capAt(officialKm());
        updatePace();
        updateGel();
    }

    // Km riportati sulla distanza ufficiale: il GPS in gara misura di piu'
    function officialKm() {
        return dist * official / total / 1000;
    }

    function capAt(km) {
        if (km < ends[0]) {
            return caps[0];
        }
        if (km < ends[1]) {
            return caps[1];
        }
        return caps[2];
    }

    private function updateHr(heartRate) {
        hr = heartRate;
        if (heartRate == null) {
            mHr = [];
            hrAvg = null;
            return;
        }
        mHr.add(heartRate);
        if (mHr.size() > HR_WINDOW) {
            mHr = mHr.slice(1, null);
        }
        var sum = 0;
        for (var i = 0; i < mHr.size(); i++) {
            sum += mHr[i];
        }
        hrAvg = (sum.toFloat() / mHr.size() + 0.5f).toNumber();
    }

    private function updatePace() {
        if (elapsed - mLastSample >= SAMPLE_S) {
            mLastSample = elapsed;
            mTimes.add(elapsed);
            mDists.add(dist);
            if (mTimes.size() > SAMPLES + 1) {
                mTimes = mTimes.slice(1, null);
                mDists = mDists.slice(1, null);
            }
        }
        // Sotto i 500 m i numeri ballano: meglio non mostrarli
        if (dist < 500) {
            projected = null;
            gap = null;
            return;
        }
        gap = (elapsed - goal * (dist / total)).toNumber();
        var left = total - dist;
        if (left <= 0) {
            projected = elapsed;
            return;
        }
        var dt = elapsed - mTimes[0];
        var dd = dist - mDists[0];
        if (dt < 60 || dd < 50) {
            projected = null;
            return;
        }
        projected = (elapsed + left * dt / dd).toNumber();
    }

    private function updateGel() {
        if (gelEvery <= 0) {
            gelIn = null;
            return;
        }
        if (elapsed < gelFirst) {
            gelCount = 0;
            gelIn = gelFirst - elapsed;
        } else {
            gelCount = (elapsed - gelFirst) / gelEvery + 1;
            gelIn = gelFirst + gelCount * gelEvery - elapsed;
        }
        // Un gel negli ultimi 10 minuti non serve piu'
        if (projected != null && elapsed + gelIn > projected - 600) {
            gelIn = null;
        }
        // Media oraria dei gel segnalati in gara (quello prima del via non conta)
        if (elapsed >= 3600) {
            carbsPerHour = (gelCount * gelCarbs * 3600.0f / elapsed).toNumber();
        } else {
            carbsPerHour = null;
        }
    }

    function overCap() {
        return cap > 0 && hrAvg != null && hrAvg > cap;
    }
}
