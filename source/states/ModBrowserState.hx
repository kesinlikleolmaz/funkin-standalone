package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;
import mods.ModManager;

class ModBrowserState extends FlxState {
    var rows:Array<Dynamic> = [];
    var selected:Int = 0;
    var status:String = "Connecting to GameBanana...";
    var busy:Bool = false;
    var listText:FlxText;
    var statusText:FlxText;

    override public function create():Void {
        super.create(); FlxG.camera.bgColor = 0xFF171522;
        var title = new FlxText(40, 35, FlxG.width - 80, "GAMEBANANA MOD BROWSER", 30);
        title.alignment = FlxTextAlign.CENTER; title.color = FlxColor.WHITE; add(title);
        listText = new FlxText(90, 115, FlxG.width - 180, "Loading popular mods...", 20);
        listText.color = 0xFFE9E5F3; add(listText);
        statusText = new FlxText(40, 610, FlxG.width - 80, "UP/DOWN: SELECT   ENTER: DOWNLOAD ZIP   ESC: BACK", 14);
        statusText.alignment = FlxTextAlign.CENTER; statusText.color = 0xFFAAA3BB; add(statusText);
        ModManager.browsePopular(function(result, error) {
            rows = result;
            status = error == "" ? (rows.length == 0 ? "No mods were returned." : "Choose a mod and press ENTER to download.") : error;
            refresh();
        });
    }

    function refresh():Void {
        var out = "";
        for (i in 0...rows.length) {
            var r = rows[i];
            var name = r._sName == null ? "Untitled mod" : Std.string(r._sName);
            out += (i == selected ? ">  " : "   ") + name + "\n";
        }
        if (out == "") out = status;
        listText.text = out;
        statusText.text = busy ? "DOWNLOADING / INSTALLING... PLEASE WAIT" : status + "\nUP/DOWN: SELECT   ENTER: DOWNLOAD ZIP   ESC: BACK";
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);
        if (busy) return;
        if (FlxG.keys.justPressed.UP && rows.length > 0) { selected = (selected - 1 + rows.length) % rows.length; refresh(); }
        if (FlxG.keys.justPressed.DOWN && rows.length > 0) { selected = (selected + 1) % rows.length; refresh(); }
        if (FlxG.keys.justPressed.ENTER && rows.length > 0) {
            var row = rows[selected];
            var id:Int = Std.parseInt(Std.string(row._idRow));
            var name:String = row._sName == null ? "GameBananaMod" : Std.string(row._sName);
            busy = true; refresh();
            ModManager.downloadMod(id, name, function(ok, message) {
                busy = false; status = message; refresh();
            });
        }
        if (FlxG.keys.justPressed.ESCAPE) FlxG.switchState(() -> new MainMenuState());
    }
}
