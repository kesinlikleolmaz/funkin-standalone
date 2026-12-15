package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.util.FlxColor;
import flixel.ui.FlxButton;
import mods.ModManager;

class MainMenuState extends FlxState {
    override public function create():Void {
        super.create();
        FlxG.camera.bgColor = 0xFF171522;
        var title = new FlxText(0, 95, FlxG.width, "FUNKIN' STANDALONE", 42);
        title.setFormat(null, 42, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, 0xFF6D42A6);
        add(title);
        var subtitle = new FlxText(0, 150, FlxG.width, "A cross-platform, Psych-inspired mod engine", 17);
        subtitle.alignment = FlxTextAlign.CENTER; subtitle.color = 0xFFBDB8CE; add(subtitle);
        addMenuButton("FREEPLAY", 260, function() FlxG.switchState(() -> new FreeplayState()));
        addMenuButton("MOD BROWSER", 330, function() FlxG.switchState(() -> new ModBrowserState()));
        addMenuButton("INSTALLED MODS", 400, function() FlxG.switchState(() -> new ModsState()));
        addMenuButton("QUIT", 470, function() { #if sys Sys.exit(0); #end });
        var note = new FlxText(0, 635, FlxG.width, "ENTER: SELECT     ESC: BACK     MODS ARE INSTALLED DISABLED BY DEFAULT", 13);
        note.alignment = FlxTextAlign.CENTER; note.color = 0xFF8F899E; add(note);
    }

    function addMenuButton(label:String, y:Float, action:Void->Void):Void {
        var b = new FlxButton(0, y, label, action);
        b.x = (FlxG.width - b.width) / 2; b.scale.set(1.7, 1.5); b.updateHitbox(); add(b);
    }
}
