package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;
import flixel.ui.FlxButton;

class FreeplayState extends FlxState {
    override public function create():Void {
        super.create(); FlxG.camera.bgColor = 0xFF171522;
        var t = new FlxText(0, 100, FlxG.width, "FREEPLAY", 38); t.alignment = FlxTextAlign.CENTER; t.color = FlxColor.WHITE; add(t);
        var info = new FlxText(120, 230, FlxG.width - 240,
            "Your engine foundation is ready. Add a compatible mod containing data/ and songs/ folders to the mods directory.\n\nSong/chart playback is the next gameplay module to implement.", 20);
        info.alignment = FlxTextAlign.CENTER; info.color = 0xFFD8D3E5; add(info);
        var back = new FlxButton(20, 20, "BACK", function() FlxG.switchState(() -> new MainMenuState())); add(back);
    }
}
