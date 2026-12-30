import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class GaraApp extends Application.AppBase {
    private var mField = null;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        mField = new GaraField();
        return [mField];
    }

    // Impostazioni sull'orologio, dal menu dell'attivita' (Campi Connect IQ)
    function getSettingsView() {
        var menu = new GaraMenu();
        return [menu, new GaraMenuDelegate(menu)];
    }

    // Impostazioni cambiate dal telefono
    function onSettingsChanged() {
        if (mField != null) {
            mField.loadSettings();
        }
        WatchUi.requestUpdate();
    }
}
