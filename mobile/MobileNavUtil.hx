package mobile;

import flixel.FlxG;
import flixel.input.FlxInput;
import flixel.input.FlxPointer;
import flixel.input.IFlxInputManager;
import flixel.input.touch.FlxTouch;
import flixel.input.touch.FlxTouchInput;

class MobileNavUtil
{
    public static var onBackPressed:Void->Void;

    public static function init():Void
    {
        #if mobile
        FlxG.signals.gameFocusLost.add(onFocusLost);
        #end
    }

    static function onFocusLost():Void
    {
        if (onBackPressed != null)
            onBackPressed();
    }

    public static function checkBackButton():Bool
    {
        #if android
        return FlxG.android.justPressed.BACK;
        #else
        return false;
        #end
    }

    public static function simulateBackPress():Void
    {
        #if android
        var input:IFlxInputManager = cast FlxG.inputs;
        if (input != null) {
            var androidBack = input.getInput(FlxG.android);
            if (androidBack != null) {
                androidBack.processPressPressRelease();
            }
        }
        #end
    }
}
