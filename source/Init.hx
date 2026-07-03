package;

import flixel.FlxG;
import flixel.FlxGame;
import flixel.util.FlxColor;
import mobile.MobileNavUtil;
import mobile.MobileControls;
import openfl.display.Sprite;
import openfl.events.Event;

class Init extends MusicBeatState
{
    override function create()
    {
        super.create();

        #if mobile
        initMobile();
        #end

        FlxG.switchState(new TitleState());
    }

    #if mobile
    function initMobile():Void
    {
        // Initialize mobile navigation
        MobileNavUtil.init();

        // Load mobile controls mode
        MobileControls.mode = MobileControls.getMode();

        // Show FPS counter option for mobile
        if (FlxG.save.data.showFPS == null)
            FlxG.save.data.showFPS = false;
    }
    #end

    override function update(elapsed:Float)
    {
        super.update(elapsed);

        #if mobile
        // Handle back button
        if (FlxG.android.justPressed.BACK)
        {
            onBackPressed();
        }
        #end
    }

    #if mobile
    function onBackPressed():Void
    {
        var state = FlxG.state;
        if (state != null)
        {
            // Navigate back based on state type
            if (Std.is(state, TitleState))
            {
                #if android
                flash.system.System.exit(0);
                #end
            }
        }
    }
    #end
}
