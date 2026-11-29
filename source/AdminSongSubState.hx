package;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/**
 * Small admin panel opened during a song (ADMIN button, or F7 on a keyboard).
 * The song is paused while it is open.
 */
class AdminSongSubState extends FlxSubState
{
	var cam:FlxCamera;
	var buttons:Array<FlxText> = [];
	var actions:Array<Void->Void> = [];
	var labelFns:Array<Void->String> = [];

	public function new()
	{
		super();
	}

	override function create()
	{
		super.create();

		cam = new FlxCamera();
		cam.bgColor = 0xB0000000;
		FlxG.cameras.add(cam, false);
		cameras = [cam];
		FlxG.mouse.visible = true;

		var panelW = 520;
		var panel = new FlxSprite((FlxG.width - panelW) / 2, 90).makeGraphic(panelW, 540, 0xF01C1C2C);
		add(panel);

		var title = new FlxText(panel.x, 110, panelW, 'ADMIN', 44);
		title.setFormat(null, 44, FlxColor.YELLOW, CENTER, OUTLINE, FlxColor.BLACK);
		add(title);

		var y = 190.0;
		addButton(y, function() return 'RESUME', function() close());
		y += 82;
		addButton(y, function() return 'SKIP SONG', function()
		{
			if (PlayState.instance != null)
				PlayState.instance.adminSkipRequested = true;
			close();
		});
		y += 82;
		addButton(y, function() return 'GOD MODE: ' + (AdminPanelState.godMode ? 'ON' : 'OFF'), function()
		{
			AdminPanelState.godMode = !AdminPanelState.godMode;
			if (PlayState.instance != null)
				PlayState.instance.setAdminGodMode(AdminPanelState.godMode);
		});
		y += 82;
		addButton(y, function() return 'BOTPLAY: ' + (PlayStateChangeables.botPlay ? 'ON' : 'OFF'), function()
		{
			PlayStateChangeables.botPlay = !PlayStateChangeables.botPlay;
			FlxG.save.data.botplay = PlayStateChangeables.botPlay;
			FlxG.save.flush();
		});
		y += 82;
		addButton(y, function() return 'RESTART SONG', function()
		{
			close();
			FlxG.resetState();
		});
		refresh();
	}

	function addButton(y:Float, label:Void->String, action:Void->Void)
	{
		var t = new FlxText((FlxG.width - 460) / 2, y, 460, '', 36);
		t.setFormat(null, 36, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
		t.borderSize = 2;
		var bg = new FlxSprite(t.x, y - 12).makeGraphic(460, 66, 0xFF2A2A40);
		add(bg);
		add(t);
		buttons.push(t);
		actions.push(action);
		labelFns.push(label);
	}

	function refresh()
	{
		for (i in 0...buttons.length)
			buttons[i].text = labelFns[i]();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.F7)
		{
			close();
			return;
		}

		if (FlxG.mouse.justPressed)
		{
			var p = FlxG.mouse.getScreenPosition(cam);
			for (i in 0...buttons.length)
			{
				var b = buttons[i];
				if (p.x >= b.x && p.x <= b.x + 460 && p.y >= b.y - 12 && p.y <= b.y + 54)
				{
					FlxG.sound.play(Paths.sound('scrollMenu'));
					actions[i]();
					if (cam != null && cam.exists)
						refresh();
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
		cam = null;
		super.close();
	}
}
