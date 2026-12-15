package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;
import mods.ModManager;

class ModsState extends FlxState {
    override public function create():Void {
        super.create(); FlxG.camera.bgColor = 0xFF171522;
        var title = new FlxText(0, 55, FlxG.width, "INSTALLED MODS", 34);
        title.alignment = FlxTextAlign.CENTER; title.color = FlxColor.WHITE; add(title);
        var installed = ModManager.listInstalled();
        var body = installed.length == 0 ? "No mods installed yet.\n\nUse MOD BROWSER to download a ZIP mod." : installed.join("\n");
        var text = new FlxText(120, 160, FlxG.width - 240, body, 21);
        text.alignment = FlxTextAlign.CENTER; text.color = 0xFFE9E5F3; add(text);
        var foot = new FlxText(40, 620, FlxG.width - 80, "MODS ARE STORED LOCALLY AND ARE NOT EXECUTED AUTOMATICALLY.\nESC: BACK", 14);
        foot.alignment = FlxTextAlign.CENTER; foot.color = 0xFFAAA3BB; add(foot);
    }
    override public function update(elapsed:Float):Void {
        super.update(elapsed);
        if (FlxG.keys.justPressed.ESCAPE) FlxG.switchState(() -> new MainMenuState());
    }
}
