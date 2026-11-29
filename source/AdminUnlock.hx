package;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import openfl.Lib;
import openfl.events.KeyboardEvent;

/**
 * The admin panel stays hidden until the code is entered:
 * typed on a keyboard anywhere in the game (PC, web, BlueStacks), or on the number pad
 * that opens after tapping the main menu's top-left corner 5 times (phones).
 * Once unlocked it stays unlocked (saved).
 */
class AdminUnlock
{
	public static inline var CODE:String = '3203857613';

	static var typed:String = '';
	static var listening:Bool = false;

	public static function unlocked():Bool
	{
		return FlxG.save.data != null && FlxG.save.data.adminUnlocked == true;
	}

	/** Starts listening for the code on the keyboard (call once at startup). */
	public static function init():Void
	{
		if (listening)
			return;
		listening = true;
		Lib.current.stage.addEventListener(KeyboardEvent.KEY_DOWN, onKey);
	}

	static function onKey(e:KeyboardEvent):Void
	{
		var c = e.keyCode;
		var digit:Int = -1;
		if (c >= 48 && c <= 57)
			digit = c - 48; // number row
		else if (c >= 96 && c <= 105)
			digit = c - 96; // number pad
		if (digit < 0)
			return;
		typed = (typed + digit).substr(-CODE.length);
		if (typed == CODE)
		{
			typed = '';
			unlock();
		}
	}

	/** Checks a code from the on-screen number pad. */
	public static function tryCode(code:String):Bool
	{
		if (code != CODE)
			return false;
		unlock();
		return true;
	}

	public static function unlock():Void
	{
		if (unlocked())
			return;
		FlxG.save.data.adminUnlocked = true;
		FlxG.save.flush();
		FlxG.sound.play(Paths.sound('confirmMenu'));
		flashMessage('ADMIN PANEL UNLOCKED');
	}

	/** Shows a short message on top of whatever is on screen. */
	public static function flashMessage(msg:String):Void
	{
		var state = FlxG.state;
		if (state == null)
			return;
		var cam = new FlxCamera();
		cam.bgColor.alpha = 0;
		FlxG.cameras.add(cam, false);
		var txt = new FlxText(0, FlxG.height * 0.42, FlxG.width, msg, 48);
		txt.setFormat(null, 48, FlxColor.YELLOW, CENTER, OUTLINE, FlxColor.BLACK);
		txt.borderSize = 3;
		txt.scrollFactor.set();
		txt.cameras = [cam];
		state.add(txt);
		FlxTween.tween(txt, {alpha: 0}, 0.6, {
			startDelay: 1.6,
			onComplete: function(_)
			{
				state.remove(txt, true);
				txt.destroy();
				if (FlxG.cameras.list.indexOf(cam) != -1)
					FlxG.cameras.remove(cam);
			}
		});
	}
}
