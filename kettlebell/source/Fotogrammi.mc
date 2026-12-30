import Toybox.Lang;

// Scritto da strumenti/animazioni/impacchetta.py: non modificare a mano.
// immagini(ex): i fotogrammi dell'esercizio. tempi(ex): coppie [fotogramma, istante in cui finisce (ms)].
// Nei movimenti di andata e ritorno gli stessi fotogrammi servono due volte.
module Fotogrammi {
    function immagini(ex) {
        switch (ex) {
            case Es.SWING: return [
                Rez.Drawables.swing_00, Rez.Drawables.swing_01, Rez.Drawables.swing_02, Rez.Drawables.swing_03,
                Rez.Drawables.swing_04, Rez.Drawables.swing_05, Rez.Drawables.swing_06, Rez.Drawables.swing_07,
                Rez.Drawables.swing_08, Rez.Drawables.swing_09, Rez.Drawables.swing_10, Rez.Drawables.swing_11,
                Rez.Drawables.swing_12, Rez.Drawables.swing_13, Rez.Drawables.swing_14, Rez.Drawables.swing_15,
                Rez.Drawables.swing_16, Rez.Drawables.swing_17, Rez.Drawables.swing_18, Rez.Drawables.swing_19
            ];
            case Es.SWING1: return [
                Rez.Drawables.swing1_00, Rez.Drawables.swing1_01, Rez.Drawables.swing1_02, Rez.Drawables.swing1_03,
                Rez.Drawables.swing1_04, Rez.Drawables.swing1_05, Rez.Drawables.swing1_06, Rez.Drawables.swing1_07,
                Rez.Drawables.swing1_08, Rez.Drawables.swing1_09, Rez.Drawables.swing1_10, Rez.Drawables.swing1_11,
                Rez.Drawables.swing1_12, Rez.Drawables.swing1_13, Rez.Drawables.swing1_14, Rez.Drawables.swing1_15,
                Rez.Drawables.swing1_16, Rez.Drawables.swing1_17, Rez.Drawables.swing1_18, Rez.Drawables.swing1_19
            ];
            case Es.SWINGALTO: return [
                Rez.Drawables.swingalto_00, Rez.Drawables.swingalto_01, Rez.Drawables.swingalto_02, Rez.Drawables.swingalto_03,
                Rez.Drawables.swingalto_04, Rez.Drawables.swingalto_05, Rez.Drawables.swingalto_06, Rez.Drawables.swingalto_07,
                Rez.Drawables.swingalto_08, Rez.Drawables.swingalto_09, Rez.Drawables.swingalto_10, Rez.Drawables.swingalto_11,
                Rez.Drawables.swingalto_12, Rez.Drawables.swingalto_13, Rez.Drawables.swingalto_14, Rez.Drawables.swingalto_15,
                Rez.Drawables.swingalto_16, Rez.Drawables.swingalto_17, Rez.Drawables.swingalto_18, Rez.Drawables.swingalto_19,
                Rez.Drawables.swingalto_20, Rez.Drawables.swingalto_21, Rez.Drawables.swingalto_22, Rez.Drawables.swingalto_23,
                Rez.Drawables.swingalto_24, Rez.Drawables.swingalto_25, Rez.Drawables.swingalto_26, Rez.Drawables.swingalto_27
            ];
            case Es.SWINGSQUAT: return [
                Rez.Drawables.swingsquat_00, Rez.Drawables.swingsquat_01, Rez.Drawables.swingsquat_02, Rez.Drawables.swingsquat_03,
                Rez.Drawables.swingsquat_04, Rez.Drawables.swingsquat_05, Rez.Drawables.swingsquat_06, Rez.Drawables.swingsquat_07,
                Rez.Drawables.swingsquat_08, Rez.Drawables.swingsquat_09, Rez.Drawables.swingsquat_10, Rez.Drawables.swingsquat_11,
                Rez.Drawables.swingsquat_12, Rez.Drawables.swingsquat_13, Rez.Drawables.swingsquat_14, Rez.Drawables.swingsquat_15,
                Rez.Drawables.swingsquat_16, Rez.Drawables.swingsquat_17, Rez.Drawables.swingsquat_18, Rez.Drawables.swingsquat_19,
                Rez.Drawables.swingsquat_20, Rez.Drawables.swingsquat_21, Rez.Drawables.swingsquat_22, Rez.Drawables.swingsquat_23,
                Rez.Drawables.swingsquat_24, Rez.Drawables.swingsquat_25, Rez.Drawables.swingsquat_26, Rez.Drawables.swingsquat_27,
                Rez.Drawables.swingsquat_28, Rez.Drawables.swingsquat_29, Rez.Drawables.swingsquat_30, Rez.Drawables.swingsquat_31,
                Rez.Drawables.swingsquat_32, Rez.Drawables.swingsquat_33, Rez.Drawables.swingsquat_34, Rez.Drawables.swingsquat_35,
                Rez.Drawables.swingsquat_36, Rez.Drawables.swingsquat_37, Rez.Drawables.swingsquat_38, Rez.Drawables.swingsquat_39,
                Rez.Drawables.swingsquat_40
            ];
            case Es.STACCO: return [
                Rez.Drawables.stacco_00, Rez.Drawables.stacco_01, Rez.Drawables.stacco_02, Rez.Drawables.stacco_03,
                Rez.Drawables.stacco_04, Rez.Drawables.stacco_05, Rez.Drawables.stacco_06, Rez.Drawables.stacco_07,
                Rez.Drawables.stacco_08, Rez.Drawables.stacco_09, Rez.Drawables.stacco_10, Rez.Drawables.stacco_11,
                Rez.Drawables.stacco_12, Rez.Drawables.stacco_13, Rez.Drawables.stacco_14
            ];
            case Es.SUMOSTACCO: return [
                Rez.Drawables.sumostacco_00, Rez.Drawables.sumostacco_01, Rez.Drawables.sumostacco_02, Rez.Drawables.sumostacco_03,
                Rez.Drawables.sumostacco_04, Rez.Drawables.sumostacco_05, Rez.Drawables.sumostacco_06, Rez.Drawables.sumostacco_07,
                Rez.Drawables.sumostacco_08, Rez.Drawables.sumostacco_09, Rez.Drawables.sumostacco_10, Rez.Drawables.sumostacco_11,
                Rez.Drawables.sumostacco_12, Rez.Drawables.sumostacco_13, Rez.Drawables.sumostacco_14
            ];
            case Es.STACCO1: return [
                Rez.Drawables.stacco1_00, Rez.Drawables.stacco1_01, Rez.Drawables.stacco1_02, Rez.Drawables.stacco1_03,
                Rez.Drawables.stacco1_04, Rez.Drawables.stacco1_05, Rez.Drawables.stacco1_06, Rez.Drawables.stacco1_07,
                Rez.Drawables.stacco1_08, Rez.Drawables.stacco1_09, Rez.Drawables.stacco1_10, Rez.Drawables.stacco1_11,
                Rez.Drawables.stacco1_12, Rez.Drawables.stacco1_13, Rez.Drawables.stacco1_14, Rez.Drawables.stacco1_15,
                Rez.Drawables.stacco1_16
            ];
            case Es.MENSOLA: return [
                Rez.Drawables.mensola_00, Rez.Drawables.mensola_01, Rez.Drawables.mensola_02, Rez.Drawables.mensola_03,
                Rez.Drawables.mensola_04, Rez.Drawables.mensola_05, Rez.Drawables.mensola_06, Rez.Drawables.mensola_07,
                Rez.Drawables.mensola_08, Rez.Drawables.mensola_09, Rez.Drawables.mensola_10, Rez.Drawables.mensola_11,
                Rez.Drawables.mensola_12, Rez.Drawables.mensola_13, Rez.Drawables.mensola_14, Rez.Drawables.mensola_15,
                Rez.Drawables.mensola_16, Rez.Drawables.mensola_17, Rez.Drawables.mensola_18, Rez.Drawables.mensola_19,
                Rez.Drawables.mensola_20, Rez.Drawables.mensola_21, Rez.Drawables.mensola_22, Rez.Drawables.mensola_23,
                Rez.Drawables.mensola_24, Rez.Drawables.mensola_25, Rez.Drawables.mensola_26, Rez.Drawables.mensola_27,
                Rez.Drawables.mensola_28
            ];
            case Es.GOBLET: return [
                Rez.Drawables.goblet_00, Rez.Drawables.goblet_01, Rez.Drawables.goblet_02, Rez.Drawables.goblet_03,
                Rez.Drawables.goblet_04, Rez.Drawables.goblet_05, Rez.Drawables.goblet_06, Rez.Drawables.goblet_07,
                Rez.Drawables.goblet_08, Rez.Drawables.goblet_09, Rez.Drawables.goblet_10, Rez.Drawables.goblet_11,
                Rez.Drawables.goblet_12, Rez.Drawables.goblet_13, Rez.Drawables.goblet_14, Rez.Drawables.goblet_15
            ];
            case Es.SQUAT: return [
                Rez.Drawables.squat_00, Rez.Drawables.squat_01, Rez.Drawables.squat_02, Rez.Drawables.squat_03,
                Rez.Drawables.squat_04, Rez.Drawables.squat_05, Rez.Drawables.squat_06, Rez.Drawables.squat_07,
                Rez.Drawables.squat_08, Rez.Drawables.squat_09, Rez.Drawables.squat_10, Rez.Drawables.squat_11,
                Rez.Drawables.squat_12, Rez.Drawables.squat_13, Rez.Drawables.squat_14, Rez.Drawables.squat_15
            ];
            case Es.SUMOSQUAT: return [
                Rez.Drawables.sumosquat_00, Rez.Drawables.sumosquat_01, Rez.Drawables.sumosquat_02, Rez.Drawables.sumosquat_03,
                Rez.Drawables.sumosquat_04, Rez.Drawables.sumosquat_05, Rez.Drawables.sumosquat_06, Rez.Drawables.sumosquat_07,
                Rez.Drawables.sumosquat_08, Rez.Drawables.sumosquat_09, Rez.Drawables.sumosquat_10, Rez.Drawables.sumosquat_11,
                Rez.Drawables.sumosquat_12, Rez.Drawables.sumosquat_13, Rez.Drawables.sumosquat_14, Rez.Drawables.sumosquat_15
            ];
            case Es.AFFONDI: return [
                Rez.Drawables.affondi_00, Rez.Drawables.affondi_01, Rez.Drawables.affondi_02, Rez.Drawables.affondi_03,
                Rez.Drawables.affondi_04, Rez.Drawables.affondi_05, Rez.Drawables.affondi_06, Rez.Drawables.affondi_07,
                Rez.Drawables.affondi_08, Rez.Drawables.affondi_09, Rez.Drawables.affondi_10, Rez.Drawables.affondi_11,
                Rez.Drawables.affondi_12, Rez.Drawables.affondi_13, Rez.Drawables.affondi_14, Rez.Drawables.affondi_15,
                Rez.Drawables.affondi_16, Rez.Drawables.affondi_17, Rez.Drawables.affondi_18, Rez.Drawables.affondi_19,
                Rez.Drawables.affondi_20, Rez.Drawables.affondi_21, Rez.Drawables.affondi_22, Rez.Drawables.affondi_23,
                Rez.Drawables.affondi_24, Rez.Drawables.affondi_25, Rez.Drawables.affondi_26, Rez.Drawables.affondi_27,
                Rez.Drawables.affondi_28, Rez.Drawables.affondi_29, Rez.Drawables.affondi_30
            ];
            case Es.REMATORE: return [
                Rez.Drawables.rematore_00, Rez.Drawables.rematore_01, Rez.Drawables.rematore_02, Rez.Drawables.rematore_03,
                Rez.Drawables.rematore_04, Rez.Drawables.rematore_05, Rez.Drawables.rematore_06, Rez.Drawables.rematore_07,
                Rez.Drawables.rematore_08, Rez.Drawables.rematore_09, Rez.Drawables.rematore_10, Rez.Drawables.rematore_11
            ];
            case Es.SPINTA: return [
                Rez.Drawables.spinta_00, Rez.Drawables.spinta_01, Rez.Drawables.spinta_02, Rez.Drawables.spinta_03,
                Rez.Drawables.spinta_04, Rez.Drawables.spinta_05, Rez.Drawables.spinta_06, Rez.Drawables.spinta_07,
                Rez.Drawables.spinta_08, Rez.Drawables.spinta_09, Rez.Drawables.spinta_10, Rez.Drawables.spinta_11,
                Rez.Drawables.spinta_12, Rez.Drawables.spinta_13, Rez.Drawables.spinta_14
            ];
            case Es.PANCA: return [
                Rez.Drawables.panca_00, Rez.Drawables.panca_01, Rez.Drawables.panca_02, Rez.Drawables.panca_03,
                Rez.Drawables.panca_04, Rez.Drawables.panca_05, Rez.Drawables.panca_06, Rez.Drawables.panca_07,
                Rez.Drawables.panca_08, Rez.Drawables.panca_09, Rez.Drawables.panca_10, Rez.Drawables.panca_11,
                Rez.Drawables.panca_12
            ];
            case Es.CROCI: return [
                Rez.Drawables.croci_00, Rez.Drawables.croci_01, Rez.Drawables.croci_02, Rez.Drawables.croci_03,
                Rez.Drawables.croci_04, Rez.Drawables.croci_05, Rez.Drawables.croci_06, Rez.Drawables.croci_07,
                Rez.Drawables.croci_08, Rez.Drawables.croci_09, Rez.Drawables.croci_10, Rez.Drawables.croci_11,
                Rez.Drawables.croci_12, Rez.Drawables.croci_13, Rez.Drawables.croci_14, Rez.Drawables.croci_15
            ];
            case Es.CURL: return [
                Rez.Drawables.curl_00, Rez.Drawables.curl_01, Rez.Drawables.curl_02, Rez.Drawables.curl_03,
                Rez.Drawables.curl_04, Rez.Drawables.curl_05, Rez.Drawables.curl_06, Rez.Drawables.curl_07,
                Rez.Drawables.curl_08, Rez.Drawables.curl_09, Rez.Drawables.curl_10, Rez.Drawables.curl_11,
                Rez.Drawables.curl_12, Rez.Drawables.curl_13, Rez.Drawables.curl_14
            ];
            case Es.STRAPPO: return [
                Rez.Drawables.strappo_00, Rez.Drawables.strappo_01, Rez.Drawables.strappo_02, Rez.Drawables.strappo_03,
                Rez.Drawables.strappo_04, Rez.Drawables.strappo_05, Rez.Drawables.strappo_06, Rez.Drawables.strappo_07,
                Rez.Drawables.strappo_08, Rez.Drawables.strappo_09, Rez.Drawables.strappo_10, Rez.Drawables.strappo_11,
                Rez.Drawables.strappo_12, Rez.Drawables.strappo_13, Rez.Drawables.strappo_14, Rez.Drawables.strappo_15,
                Rez.Drawables.strappo_16, Rez.Drawables.strappo_17, Rez.Drawables.strappo_18, Rez.Drawables.strappo_19,
                Rez.Drawables.strappo_20, Rez.Drawables.strappo_21, Rez.Drawables.strappo_22, Rez.Drawables.strappo_23,
                Rez.Drawables.strappo_24, Rez.Drawables.strappo_25, Rez.Drawables.strappo_26, Rez.Drawables.strappo_27,
                Rez.Drawables.strappo_28, Rez.Drawables.strappo_29
            ];
            case Es.WINDMILL: return [
                Rez.Drawables.windmill_00, Rez.Drawables.windmill_01, Rez.Drawables.windmill_02, Rez.Drawables.windmill_03,
                Rez.Drawables.windmill_04, Rez.Drawables.windmill_05, Rez.Drawables.windmill_06, Rez.Drawables.windmill_07,
                Rez.Drawables.windmill_08, Rez.Drawables.windmill_09, Rez.Drawables.windmill_10, Rez.Drawables.windmill_11,
                Rez.Drawables.windmill_12, Rez.Drawables.windmill_13, Rez.Drawables.windmill_14, Rez.Drawables.windmill_15,
                Rez.Drawables.windmill_16, Rez.Drawables.windmill_17, Rez.Drawables.windmill_18
            ];
            case Es.TWIST: return [
                Rez.Drawables.twist_00, Rez.Drawables.twist_01, Rez.Drawables.twist_02, Rez.Drawables.twist_03,
                Rez.Drawables.twist_04, Rez.Drawables.twist_05, Rez.Drawables.twist_06, Rez.Drawables.twist_07,
                Rez.Drawables.twist_08, Rez.Drawables.twist_09, Rez.Drawables.twist_10, Rez.Drawables.twist_11,
                Rez.Drawables.twist_12, Rez.Drawables.twist_13, Rez.Drawables.twist_14, Rez.Drawables.twist_15,
                Rez.Drawables.twist_16
            ];
            case Es.SITUP: return [
                Rez.Drawables.situp_00, Rez.Drawables.situp_01, Rez.Drawables.situp_02, Rez.Drawables.situp_03,
                Rez.Drawables.situp_04, Rez.Drawables.situp_05, Rez.Drawables.situp_06, Rez.Drawables.situp_07,
                Rez.Drawables.situp_08, Rez.Drawables.situp_09, Rez.Drawables.situp_10, Rez.Drawables.situp_11,
                Rez.Drawables.situp_12, Rez.Drawables.situp_13, Rez.Drawables.situp_14, Rez.Drawables.situp_15,
                Rez.Drawables.situp_16, Rez.Drawables.situp_17
            ];
            case Es.GAMBE: return [
                Rez.Drawables.gambe_00, Rez.Drawables.gambe_01, Rez.Drawables.gambe_02, Rez.Drawables.gambe_03,
                Rez.Drawables.gambe_04, Rez.Drawables.gambe_05, Rez.Drawables.gambe_06, Rez.Drawables.gambe_07,
                Rez.Drawables.gambe_08, Rez.Drawables.gambe_09, Rez.Drawables.gambe_10, Rez.Drawables.gambe_11,
                Rez.Drawables.gambe_12, Rez.Drawables.gambe_13, Rez.Drawables.gambe_14, Rez.Drawables.gambe_15
            ];
            default: return [
                Rez.Drawables.camminata_00, Rez.Drawables.camminata_01, Rez.Drawables.camminata_02, Rez.Drawables.camminata_03,
                Rez.Drawables.camminata_04, Rez.Drawables.camminata_05, Rez.Drawables.camminata_06, Rez.Drawables.camminata_07,
                Rez.Drawables.camminata_08, Rez.Drawables.camminata_09, Rez.Drawables.camminata_10, Rez.Drawables.camminata_11,
                Rez.Drawables.camminata_12, Rez.Drawables.camminata_13, Rez.Drawables.camminata_14, Rez.Drawables.camminata_15,
                Rez.Drawables.camminata_16, Rez.Drawables.camminata_17, Rez.Drawables.camminata_18, Rez.Drawables.camminata_19
            ];
        }
    }

    function tempi(ex) {
        switch (ex) {
            case Es.SWING: return [0, 64, 1, 129, 2, 194, 3, 258, 4, 322, 5, 387, 6, 452, 7, 516, 8, 580, 9, 645, 10, 710, 11, 774, 12, 838, 13, 903, 14, 968, 15, 1032, 16, 1096, 17, 1161, 18, 1226, 19, 1290];
            case Es.SWING1: return [0, 64, 1, 129, 2, 194, 3, 258, 4, 322, 5, 387, 6, 452, 7, 516, 8, 580, 9, 645, 10, 710, 11, 774, 12, 838, 13, 903, 14, 968, 15, 1032, 16, 1096, 17, 1161, 18, 1226, 19, 1290];
            case Es.SWINGALTO: return [0, 68, 1, 136, 2, 204, 3, 271, 4, 339, 5, 407, 6, 475, 7, 543, 8, 611, 9, 679, 10, 746, 11, 814, 12, 882, 13, 950, 14, 1370, 15, 1436, 16, 1503, 17, 1569, 18, 1636, 19, 1702, 20, 1769, 21, 1835, 22, 1901, 23, 1968, 24, 2034, 25, 2101, 26, 2167, 27, 2234];
            case Es.SWINGSQUAT: return [0, 66, 1, 131, 2, 197, 3, 262, 4, 328, 5, 394, 6, 459, 7, 525, 8, 591, 9, 656, 10, 722, 11, 788, 12, 853, 13, 919, 14, 984, 15, 1050, 16, 1115, 17, 1180, 18, 1245, 19, 1310, 20, 1375, 21, 1440, 22, 1505, 23, 1570, 24, 1635, 25, 1700, 26, 1850, 25, 1920, 24, 1990, 23, 2060, 22, 2130, 21, 2200, 20, 2270, 19, 2340, 18, 2410, 17, 2480, 16, 2600, 27, 2665, 28, 2731, 29, 2796, 30, 2861, 31, 2927, 32, 2992, 33, 3057, 34, 3123, 35, 3188, 36, 3253, 37, 3319, 38, 3384, 39, 3449, 40, 3515];
            case Es.STACCO: return [0, 68, 1, 136, 2, 204, 3, 271, 4, 339, 5, 407, 6, 475, 7, 543, 8, 611, 9, 679, 10, 746, 11, 814, 12, 882, 13, 950, 14, 1300, 13, 1371, 12, 1443, 11, 1514, 10, 1586, 9, 1657, 8, 1729, 7, 1800, 6, 1871, 5, 1943, 4, 2014, 3, 2086, 2, 2157, 1, 2229, 0, 2479];
            case Es.SUMOSTACCO: return [0, 68, 1, 136, 2, 204, 3, 271, 4, 339, 5, 407, 6, 475, 7, 543, 8, 611, 9, 679, 10, 746, 11, 814, 12, 882, 13, 950, 14, 1300, 13, 1371, 12, 1443, 11, 1514, 10, 1586, 9, 1657, 8, 1729, 7, 1800, 6, 1871, 5, 1943, 4, 2014, 3, 2086, 2, 2157, 1, 2229, 0, 2479];
            case Es.STACCO1: return [0, 75, 1, 150, 2, 225, 3, 300, 4, 375, 5, 450, 6, 525, 7, 600, 8, 675, 9, 750, 10, 825, 11, 900, 12, 975, 13, 1050, 14, 1125, 15, 1200, 16, 1500, 15, 1569, 14, 1638, 13, 1706, 12, 1775, 11, 1844, 10, 1912, 9, 1981, 8, 2050, 7, 2119, 6, 2188, 5, 2256, 4, 2325, 3, 2394, 2, 2462, 1, 2531, 0, 2831];
            case Es.MENSOLA: return [0, 76, 1, 151, 2, 227, 3, 303, 4, 379, 5, 454, 6, 530, 7, 606, 8, 681, 9, 757, 10, 833, 11, 909, 12, 984, 13, 1060, 14, 1136, 15, 1211, 16, 1287, 17, 1363, 18, 1439, 19, 1514, 20, 1590, 21, 1666, 22, 1741, 23, 1817, 24, 1893, 25, 1969, 26, 2044, 27, 2120, 28, 2570, 27, 2638, 26, 2706, 25, 2774, 24, 2841, 23, 2909, 22, 2977, 21, 3045, 20, 3113, 19, 3181, 18, 3249, 17, 3316, 16, 3384, 15, 3452, 14, 3520, 13, 3588, 12, 3656, 11, 3724, 10, 3791, 9, 3859, 8, 3927, 7, 3995, 6, 4063, 5, 4131, 4, 4199, 3, 4266, 2, 4334, 1, 4402, 0, 4652];
            case Es.GOBLET: return [0, 67, 1, 133, 2, 200, 3, 267, 4, 333, 5, 400, 6, 467, 7, 533, 8, 600, 9, 667, 10, 733, 11, 800, 12, 867, 13, 933, 14, 1000, 15, 1300, 14, 1360, 13, 1420, 12, 1480, 11, 1540, 10, 1600, 9, 1660, 8, 1720, 7, 1780, 6, 1840, 5, 1900, 4, 1960, 3, 2020, 2, 2080, 1, 2140, 0, 2390];
            case Es.SQUAT: return [0, 67, 1, 133, 2, 200, 3, 267, 4, 333, 5, 400, 6, 467, 7, 533, 8, 600, 9, 667, 10, 733, 11, 800, 12, 867, 13, 933, 14, 1000, 15, 1300, 14, 1360, 13, 1420, 12, 1480, 11, 1540, 10, 1600, 9, 1660, 8, 1720, 7, 1780, 6, 1840, 5, 1900, 4, 1960, 3, 2020, 2, 2080, 1, 2140, 0, 2390];
            case Es.SUMOSQUAT: return [0, 67, 1, 133, 2, 200, 3, 267, 4, 333, 5, 400, 6, 467, 7, 533, 8, 600, 9, 667, 10, 733, 11, 800, 12, 867, 13, 933, 14, 1000, 15, 1300, 14, 1360, 13, 1420, 12, 1480, 11, 1540, 10, 1600, 9, 1660, 8, 1720, 7, 1780, 6, 1840, 5, 1900, 4, 1960, 3, 2020, 2, 2080, 1, 2140, 0, 2390];
            case Es.AFFONDI: return [0, 67, 1, 133, 2, 200, 3, 267, 4, 333, 5, 400, 6, 467, 7, 533, 8, 600, 9, 667, 10, 733, 11, 800, 12, 867, 13, 933, 14, 1000, 15, 1180, 14, 1244, 13, 1308, 12, 1372, 11, 1436, 10, 1500, 9, 1564, 8, 1628, 7, 1692, 6, 1756, 5, 1820, 4, 1884, 3, 1948, 2, 2012, 1, 2076, 0, 2256, 16, 2323, 17, 2389, 18, 2456, 19, 2523, 20, 2589, 21, 2656, 22, 2723, 23, 2789, 24, 2856, 25, 2923, 26, 2989, 27, 3056, 28, 3123, 29, 3189, 30, 3369, 29, 3433, 28, 3497, 27, 3561, 26, 3625, 25, 3689, 24, 3753, 23, 3817, 22, 3881, 21, 3945, 20, 4009, 19, 4073, 18, 4137, 17, 4201, 16, 4265, 0, 4445];
            case Es.REMATORE: return [0, 64, 1, 127, 2, 191, 3, 255, 4, 318, 5, 382, 6, 445, 7, 509, 8, 573, 9, 636, 10, 700, 11, 1050, 10, 1132, 9, 1214, 8, 1295, 7, 1377, 6, 1459, 5, 1541, 4, 1623, 3, 1705, 2, 1786, 1, 1868, 0, 2068];
            case Es.SPINTA: return [0, 64, 1, 129, 2, 193, 3, 257, 4, 321, 5, 386, 6, 450, 7, 514, 8, 579, 9, 643, 10, 707, 11, 771, 12, 836, 13, 900, 14, 1300, 13, 1371, 12, 1443, 11, 1514, 10, 1586, 9, 1657, 8, 1729, 7, 1800, 6, 1871, 5, 1943, 4, 2014, 3, 2086, 2, 2157, 1, 2229, 0, 2529];
            case Es.PANCA: return [0, 67, 1, 133, 2, 200, 3, 267, 4, 333, 5, 400, 6, 467, 7, 533, 8, 600, 9, 667, 10, 733, 11, 800, 12, 1150, 11, 1233, 10, 1317, 9, 1400, 8, 1483, 7, 1567, 6, 1650, 5, 1733, 4, 1817, 3, 1900, 2, 1983, 1, 2067, 0, 2317];
            case Es.CROCI: return [0, 67, 1, 133, 2, 200, 3, 267, 4, 333, 5, 400, 6, 467, 7, 533, 8, 600, 9, 667, 10, 733, 11, 800, 12, 867, 13, 933, 14, 1000, 15, 1350, 14, 1437, 13, 1523, 12, 1610, 11, 1697, 10, 1783, 9, 1870, 8, 1957, 7, 2043, 6, 2130, 5, 2217, 4, 2303, 3, 2390, 2, 2477, 1, 2563, 0, 2863];
            case Es.CURL: return [0, 64, 1, 129, 2, 193, 3, 257, 4, 321, 5, 386, 6, 450, 7, 514, 8, 579, 9, 643, 10, 707, 11, 771, 12, 836, 13, 900, 14, 1250, 13, 1329, 12, 1407, 11, 1486, 10, 1564, 9, 1643, 8, 1721, 7, 1800, 6, 1879, 5, 1957, 4, 2036, 3, 2114, 2, 2193, 1, 2271, 0, 2571];
            case Es.STRAPPO: return [0, 66, 1, 132, 2, 199, 3, 265, 4, 331, 5, 398, 6, 464, 7, 530, 8, 596, 9, 662, 10, 729, 11, 795, 12, 861, 13, 928, 14, 994, 15, 1060, 16, 1610, 17, 1674, 18, 1739, 19, 1803, 20, 1867, 21, 1931, 22, 1996, 23, 2060, 24, 2124, 25, 2189, 26, 2253, 27, 2317, 28, 2381, 29, 2446];
            case Es.WINDMILL: return [0, 83, 1, 167, 2, 250, 3, 333, 4, 417, 5, 500, 6, 583, 7, 667, 8, 750, 9, 833, 10, 917, 11, 1000, 12, 1083, 13, 1167, 14, 1250, 15, 1333, 16, 1417, 17, 1500, 18, 1950, 17, 2028, 16, 2106, 15, 2183, 14, 2261, 13, 2339, 12, 2417, 11, 2494, 10, 2572, 9, 2650, 8, 2728, 7, 2806, 6, 2883, 5, 2961, 4, 3039, 3, 3117, 2, 3194, 1, 3272, 0, 3622];
            case Es.TWIST: return [0, 62, 1, 125, 2, 188, 3, 250, 4, 312, 5, 375, 6, 438, 7, 500, 8, 562, 9, 625, 10, 688, 11, 750, 12, 812, 13, 875, 14, 938, 15, 1000, 16, 1120, 15, 1182, 14, 1245, 13, 1308, 12, 1370, 11, 1432, 10, 1495, 9, 1558, 8, 1620, 7, 1682, 6, 1745, 5, 1808, 4, 1870, 3, 1932, 2, 1995, 1, 2058, 0, 2178];
            case Es.SITUP: return [0, 65, 1, 129, 2, 194, 3, 259, 4, 324, 5, 388, 6, 453, 7, 518, 8, 582, 9, 647, 10, 712, 11, 776, 12, 841, 13, 906, 14, 971, 15, 1035, 16, 1100, 17, 1450, 16, 1524, 15, 1597, 14, 1671, 13, 1744, 12, 1818, 11, 1891, 10, 1965, 9, 2038, 8, 2112, 7, 2185, 6, 2259, 5, 2332, 4, 2406, 3, 2479, 2, 2553, 1, 2626, 0, 2926];
            case Es.GAMBE: return [0, 70, 1, 140, 2, 210, 3, 280, 4, 350, 5, 420, 6, 490, 7, 560, 8, 630, 9, 700, 10, 770, 11, 840, 12, 910, 13, 980, 14, 1050, 15, 1300, 14, 1393, 13, 1487, 12, 1580, 11, 1673, 10, 1767, 9, 1860, 8, 1953, 7, 2047, 6, 2140, 5, 2233, 4, 2327, 3, 2420, 2, 2513, 1, 2607, 0, 2857];
            default: return [0, 66, 1, 132, 2, 198, 3, 264, 4, 330, 5, 396, 6, 462, 7, 528, 8, 594, 9, 660, 10, 726, 11, 792, 12, 858, 13, 924, 14, 990, 15, 1056, 16, 1122, 17, 1188, 18, 1254, 19, 1320];
        }
    }
}
