package;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/**
 * Number pad for entering the admin code on a touch screen.
 * Opened by tapping the main menu's top-left corner 5 times.
 */
class AdminCodeSubState extends FlxSubState
{
	var cam:FlxCamera;
	var entry:String = '';
	var display:FlxText;
	var keys:Array<FlxSprite> = [];
	var keyValues:Array<String> = [];

	public function new()
	{
		super();
	}

	override function create()
	{
		super.create();

		cam = new FlxCamera();
		cam.bgColor = 0xCC000000;
		FlxG.cameras.add(cam, false);
		cameras = [cam];
		FlxG.mouse.visible = true;

		var title = new FlxText(0, 40, FlxG.width, 'ENTER CODE', 40);
		title.setFormat(null, 40, FlxColor.YELLOW, CENTER, OUTLINE, FlxColor.BLACK);
		add(title);

		display = new FlxText(0, 95, FlxG.width, '', 44);
		display.setFormat(null, 44, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
		add(display);

		var labels = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'DEL', '0', 'OK'];
		var w = 150, h = 100, gap = 12;
		var left = (FlxG.width - (w * 3 + gap * 2)) / 2;
		var top = 170.0;
		for (i in 0...labels.length)
		{
			var x = left + (i % 3) * (w + gap);
			var y = top + Std.int(i / 3) * (h + gap);
			var box = new FlxSprite(x, y).makeGraphic(w, h, labels[i] == 'OK' ? 0xFF2E7D32 : (labels[i] == 'DEL' ? 0xFF6A1B1B : 0xFF2A2A40));
			add(box);
			var t = new FlxText(x, y + h / 2 - 20, w, labels[i], 36);
			t.setFormat(null, 36, FlxColor.WHITE, CENTER);
			add(t);
			keys.push(box);
			keyValues.push(labels[i]);
		}

		var close = new FlxText(FlxG.width - 200, 30, 180, 'CLOSE X', 32);
		close.setFormat(null, 32, FlxColor.WHITE, RIGHT, OUTLINE, FlxColor.BLACK);
		add(close);
		keys.push(close);
		keyValues.push('CLOSE');

		refresh();
	}

	function refresh()
	{
		var shown = '';
		for (i in 0...entry.length)
			shown += '*';
		display.text = shown == '' ? '_' : shown;
		display.color = FlxColor.WHITE;
	}

	function press(v:String)
	{
		switch (v)
		{
			case 'CLOSE':
				close();
			case 'DEL':
				entry = entry.substr(0, entry.length - 1);
				refresh();
			case 'OK':
				if (AdminUnlock.tryCode(entry))
					close();
				else
				{
					entry = '';
					display.text = 'WRONG CODE';
					display.color = FlxColor.RED;
					FlxG.sound.play(Paths.sound('cancelMenu'));
				}
			default:
				if (entry.length < 16)
					entry += v;
				refresh();
		}
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.BACKSPACE && entry == '')
		{
			close();
			return;
		}

		if (FlxG.mouse.justPressed)
		{
			var p = FlxG.mouse.getScreenPosition(cam);
			for (i in 0...keys.length)
			{
				var k = keys[i];
				if (p.x >= k.x && p.x <= k.x + k.width && p.y >= k.y && p.y <= k.y + k.height)
				{
					press(keyValues[i]);
					break;
				}
			}
			p.put();
		}
	}

	override function close()
	{
		if (cam != null && FlxG.cameras.list.indexOf(cam) != -1)
			FlxG.cameras.remove(cam);
		super.close();
	}
}
