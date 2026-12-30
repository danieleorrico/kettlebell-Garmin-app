import Toybox.Lang;

// Le schede, uguali a quelle su Intervals.icu al 23/12/2026.
// Per cambiarle si modifica solo questo file.
//   :n    nome            :s  serie
//   :r    ripetizioni     :t  secondi (al posto delle ripetizioni)
//   :lati true = tempo ripetuto a sinistra e a destra
//   :x    testo accanto alle ripetizioni
//   :p    recupero in secondi dopo ogni serie
//   :log  true = chiede le ripetizioni fatte e le ricorda
module Schede {
    function get(id) {
        if (id == :kettlebell) {
            return kettlebell();
        }
        if (id == :elastici) {
            return elastici();
        }
        return mobilita();
    }

    function kettlebell() {
        return [
            {:n => "Open book", :s => 1, :r => 8, :x => "per lato", :p => 5},
            {:n => "Halo kettlebell", :s => 1, :r => 8, :x => "per verso", :p => 5},
            {:n => "Flessioni scapolari", :s => 1, :r => 10, :p => 30},
            {:n => "Spinta sopra la testa", :s => 3, :r => 8, :x => "per braccio (6-8)", :p => 60, :log => true},
            {:n => "Rematore un braccio", :s => 3, :r => 10, :x => "per lato", :p => 60, :log => true},
            {:n => "Flessioni ginocchia", :s => 3, :r => 12, :x => "da 8 a 12", :p => 60, :log => true},
            {:n => "Face pull elastico", :s => 2, :r => 15, :p => 60},
            {:n => "Carry da valigia", :s => 2, :t => 30, :lati => true, :p => 60},
            {:n => "Tricipiti elastico", :s => 2, :r => 12, :p => 60},
            {:n => "Plank frontale", :s => 3, :t => 30, :p => 30},
            {:n => "Get-up a vuoto", :s => 1, :r => 3, :x => "per lato", :p => 0}
        ];
    }

    function elastici() {
        return [
            {:n => "Open book", :s => 1, :r => 8, :x => "per lato", :p => 5},
            {:n => "Circonduzioni braccia", :s => 1, :r => 10, :x => "avanti + 10 indietro", :p => 5},
            {:n => "Flessioni scapolari", :s => 1, :r => 10, :p => 30},
            {:n => "Flessioni ginocchia", :s => 3, :r => 12, :x => "da 8 a 12", :p => 60, :log => true},
            {:n => "Rematore elastico", :s => 3, :r => 12, :p => 60},
            {:n => "Face pull elastico", :s => 2, :r => 15, :p => 60},
            {:n => "Spinte sopra la testa", :s => 2, :r => 10, :x => "elastico", :p => 60},
            {:n => "Curl elastico", :s => 2, :r => 12, :p => 60},
            {:n => "Tricipiti elastico", :s => 2, :r => 12, :p => 60},
            {:n => "Plank frontale", :s => 3, :t => 30, :p => 30},
            {:n => "Plank laterale", :s => 2, :t => 20, :lati => true, :p => 30}
        ];
    }

    function mobilita() {
        return [
            {:n => "Open book", :s => 2, :r => 8, :x => "per lato", :p => 5},
            {:n => "Torace foam roller", :s => 2, :r => 10, :p => 5},
            {:n => "Infila l'ago", :s => 1, :r => 8, :x => "per lato", :p => 5},
            {:n => "Wall slide", :s => 2, :r => 10, :p => 10},
            {:n => "Affondo braccio in alto", :s => 2, :t => 40, :lati => true, :p => 5},
            {:n => "Anche 90/90", :s => 1, :r => 8, :x => "cambi per lato", :p => 5},
            {:n => "Posteriori coscia", :s => 3, :t => 30, :lati => true, :p => 5}
        ];
    }
}
