package mobile;

import flixel.FlxG;
import flixel.input.FlxInput;
import flixel.input.actions.FlxActionInput;
import flixel.input.actions.FlxActionInputDigital;
import flixel.input.actions.FlxActionInputDynamic;
import flixel.input.gamepad.FlxGamepadInputID;
import flixel.input.keyboard.FlxKey;

enum MobileControlsMode
{
    LEFT_FULL;
    RIGHT_FULL;
    A_B;
    A_B_X_Y;
}

class MobileControls
{
    public static var mode:MobileControlsMode = LEFT_FULL;

    public static function setMode(newMode:MobileControlsMode):Void
    {
        mode = newMode;
        FlxG.save.data.mobileControlsMode = Std.int(newMode);
        FlxG.save.flush();
    }

    public static function getMode():MobileControlsMode
    {
        if (FlxG.save.data.mobileControlsMode != null)
            return cast FlxG.save.data.mobileControlsMode;
        return LEFT_FULL;
    }
}
