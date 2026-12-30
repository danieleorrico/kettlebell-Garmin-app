import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MattinaApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var menu = new WatchUi.Menu2({:title => "Mattina"});
        menu.addItem(new WatchUi.MenuItem("Forza kettlebell", "30 min circa", :kettlebell, null));
        menu.addItem(new WatchUi.MenuItem("Forza elastici", "30 min circa", :elastici, null));
        menu.addItem(new WatchUi.MenuItem("Mobilità", "15 min circa", :mobilita, null));
        return [menu, new ScelteDelegate()];
    }
}

class ScelteDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var id = item.getId();
        var view = new SedutaView(new Seduta(Schede.get(id)), id != :mobilita);
        WatchUi.pushView(view, new SedutaDelegate(view), WatchUi.SLIDE_LEFT);
    }
}
