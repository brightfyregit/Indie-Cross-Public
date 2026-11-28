package;

#if !(mobile || html5)

import flixel.input.gamepad.FlxGamepad;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import openfl.events.Event;
import vlc.VlcBitmap;

// THIS IS FOR TESTING
// DONT STEAL MY CODE >:(
class VideoHandler
{
	public var finishCallback:Void->Void;
	public var stateCallback:FlxState;

	public var bitmap:VlcBitmap;

	public var sprite:FlxSprite;

	public var fadeToBlack:Bool = false;

	public var fadeFromBlack:Bool = false;

	public var allowSkip:Bool = false;

	public function new()
	{
		FlxG.autoPause = false;
	}

	public function playMP4(path:String, ?repeat:Bool = false, ?outputTo:FlxSprite = null, ?isWindow:Bool = false, ?isFullscreen:Bool = false,
			?midSong:Bool = false):Void
	{
		#if cpp
		if (!midSong)
		{
			if (FlxG.sound.music != null)
			{
				FlxG.sound.music.stop();
			}
		}

		bitmap = new VlcBitmap();
		bitmap.set_height(FlxG.stage.stageHeight);
		bitmap.set_width(FlxG.stage.stageHeight * (16 / 9));

		trace("Setting width to " + FlxG.stage.stageHeight * (16 / 9));
		trace("Setting height to " + FlxG.stage.stageHeight);

		bitmap.onVideoReady = onVLCVideoReady;
		bitmap.onComplete = onVLCComplete;
		bitmap.onError = onVLCError;

		FlxG.stage.addEventListener(Event.ENTER_FRAME, update);
		FlxG.stage.addEventListener(Event.ENTER_FRAME, fixVolume);
		fixVolume(null);

		if (repeat)
			bitmap.repeat = -1;
		else
			bitmap.repeat = 0;

		bitmap.inWindow = isWindow;
		bitmap.fullscreen = isFullscreen;

		FlxG.addChildBelowMouse(bitmap);
		bitmap.play(checkFile(path));

		if (outputTo != null)
		{
			// lol this is bad kek
			bitmap.alpha = 0;

			sprite = outputTo;
		}

		#end
	}

	function checkFile(fileName:String):String
	{
		var pDir = "";
		var appDir = "file:///" + Sys.getCwd() + "/";

		if (fileName.indexOf(":") == -1) // Not a path
			pDir = appDir;
		else if (fileName.indexOf("file://") == -1 || fileName.indexOf("http") == -1) // C:, D: etc? ..missing "file:///" ?
			pDir = "file:///";

		return pDir + fileName;
	}

	/////////////////////////////////////////////////////////////////////////////////////

	function onVLCVideoReady()
	{
		trace("video loaded!");

		#if cpp
		if (sprite != null)
			sprite.loadGraphic(bitmap.bitmapData);
		#end

		if (fadeFromBlack)
		{
			FlxG.camera.fade(FlxColor.BLACK, 0, false);
		}
	}

	function fixVolume(e:Event)
	{
		bitmap.volume = 0;
		if (!FlxG.sound.muted && FlxG.sound.volume > 0.01) 
		{
			bitmap.volume = FlxG.sound.volume * 0.5 + 0.5;
		}
	}

	public function onVLCComplete()
	{
		#if cpp
		bitmap.stop();

		// Clean player, just in case! Actually no.

		if (fadeToBlack)
		{
			FlxG.camera.fade(FlxColor.BLACK, 0, false);
		}

		if (fadeFromBlack)
		{
			FlxG.camera.fade(FlxColor.BLACK, 1, true);
		}

		trace("Big, Big Chungus, Big Chungus!");

		new FlxTimer().start(0.3, function(tmr:FlxTimer)
		{
			if (finishCallback != null)
			{
				finishCallback();
			}
			else if (stateCallback != null)
			{
				LoadingState.loadAndSwitchState(stateCallback);
			}

			bitmap.dispose();

			if (FlxG.game.contains(bitmap))
			{
				FlxG.game.removeChild(bitmap);
			}
		});
		#end
	}

	public function kill()
	{
		#if cpp
		bitmap.stop();

		if (finishCallback != null)
		{
			finishCallback();
		}

		bitmap.visible = false;
		#end
	}

	function onVLCError()
	{
		if (finishCallback != null)
		{
			finishCallback();
		}
		else if (stateCallback != null)
		{
			LoadingState.loadAndSwitchState(stateCallback);
		}
	}

	function update(e:Event)
	{
		if (FlxG.keys.justPressed.ENTER)
		{
			trySkip();
		}
		
		var gamepad:FlxGamepad = FlxG.gamepads.lastActive;

		if (gamepad != null)
		{
			if (gamepad.justPressed.B)
			{
				trySkip();
			}
		}

		bitmap.volume = FlxG.sound.volume + 0.3; // shitty volume fix. then make it louder.

		if (FlxG.sound.volume <= 0.1)
			bitmap.volume = 0;
	}

	function trySkip()
	{
		if (allowSkip)
		{
			if (bitmap.isPlaying)
			{
				onVLCComplete();
			}
		}
	}
}
#end

#if (mobile || html5)
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.system.FlxSound;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import openfl.Lib;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.events.Event;
import openfl.geom.Point;
import openfl.utils.Assets;

using StringTools;

/**
 * Phones have no video player, so on mobile every cutscene is played as pictures plus its sound.
 * The build turns `assets/videos/NAME.mp4` into `assets/videoframes/NAME/` holding
 * `f0001.jpg ...`, `audio.ogg` (when the video has sound) and `info.txt` ("fps frames width height audio").
 * Same functions and fields as the desktop (VLC) version, so the game code is unchanged.
 */
class VideoHandler
{
	public var finishCallback:Void->Void;
	public var stateCallback:FlxState;

	public var bitmap:VideoFrames;

	public var sprite:FlxSprite;

	public var fadeToBlack:Bool = false;

	public var fadeFromBlack:Bool = false;

	public var allowSkip:Bool = false;

	var overlay:Bitmap;
	var skipButton:openfl.display.Sprite;
	var completed:Bool = false;
	var listening:Bool = false;

	public function new()
	{
		FlxG.autoPause = false;
	}

	public function playMP4(path:String, ?repeat:Bool = false, ?outputTo:FlxSprite = null, ?isWindow:Bool = false, ?isFullscreen:Bool = false,
			?midSong:Bool = false):Void
	{
		if (!midSong)
		{
			if (FlxG.sound.music != null)
			{
				FlxG.sound.music.stop();
			}
		}

		bitmap = new VideoFrames(path, repeat);
		trace('VIDEO play ' + path + ' ok=' + bitmap.ok + ' frames=' + bitmap.frameCount + ' fps=' + bitmap.fps);

		if (!bitmap.ok)
		{
			// no pictures for this video: carry on as if it ended
			new FlxTimer().start(0.05, function(tmr:FlxTimer) onVLCError());
			return;
		}

		if (outputTo != null)
		{
			sprite = outputTo;
			sprite.loadGraphic(bitmap.canvas);
			// pictures are stored smaller than the video: draw them back at the video's size
			sprite.origin.set(0, 0);
			sprite.offset.set(0, 0);
			sprite.scale.set(bitmap.videoWidth / bitmap.canvas.width, bitmap.videoHeight / bitmap.canvas.height);
		}
		else
		{
			overlay = new Bitmap(bitmap.canvas, null, true);
			FlxG.addChildBelowMouse(overlay);
			fitOverlay();
		}

		FlxG.stage.addEventListener(Event.ENTER_FRAME, update);
		listening = true;

		bitmap.play();
		onVLCVideoReady();
		// cutscenes only: not the looping / mid-song background videos
		if (!midSong && !repeat)
			addSkipButton();
	}

	/** A SKIP button in the top-right corner: skips every cutscene, even ones the game marks unskippable. */
	function addSkipButton()
	{
		var h:Float = Math.max(48, FlxG.stage.stageHeight * 0.09);

		var label = new openfl.text.TextField();
		label.defaultTextFormat = new openfl.text.TextFormat(null, Std.int(h * 0.45), 0xFFFFFF, true);
		label.text = 'SKIP >>';
		label.autoSize = openfl.text.TextFieldAutoSize.LEFT;
		label.selectable = false;
		label.mouseEnabled = false;

		var w:Float = label.width + h * 0.8;
		skipButton = new openfl.display.Sprite();
		skipButton.graphics.beginFill(0x000000, 0.55);
		skipButton.graphics.lineStyle(2, 0xFFFFFF, 0.8);
		skipButton.graphics.drawRoundRect(0, 0, w, h, h * 0.4, h * 0.4);
		skipButton.graphics.endFill();
		label.x = (w - label.width) / 2;
		label.y = (h - label.height) / 2;
		skipButton.addChild(label);
		skipButton.buttonMode = true;
		skipButton.x = FlxG.stage.stageWidth - w - h * 0.3;
		skipButton.y = h * 0.3;
		skipButton.addEventListener(openfl.events.MouseEvent.MOUSE_DOWN, function(e:openfl.events.MouseEvent)
		{
			e.stopPropagation();
			trace('VIDEO skip button');
			if (!completed)
				onVLCComplete();
		});
		FlxG.stage.addChild(skipButton);
		FlxG.signals.preStateSwitch.addOnce(removeSkipButton);
	}

	function removeSkipButton()
	{
		if (skipButton != null)
		{
			if (skipButton.parent != null)
				skipButton.parent.removeChild(skipButton);
			skipButton = null;
		}
	}

	function fitOverlay()
	{
		if (overlay == null)
			return;

		var scale:Float = Math.min(FlxG.stage.stageWidth / bitmap.canvas.width, FlxG.stage.stageHeight / bitmap.canvas.height);
		overlay.scaleX = overlay.scaleY = scale;
		overlay.x = (FlxG.stage.stageWidth - bitmap.canvas.width * scale) / 2;
		overlay.y = (FlxG.stage.stageHeight - bitmap.canvas.height * scale) / 2;
	}

	function onVLCVideoReady()
	{
		trace("video loaded!");

		if (fadeFromBlack)
		{
			FlxG.camera.fade(FlxColor.BLACK, 0, false);
		}
	}

	public function onVLCComplete()
	{
		if (completed)
			return;
		completed = true;

		stopListening();
		bitmap.stop();

		if (fadeToBlack)
		{
			FlxG.camera.fade(FlxColor.BLACK, 0, false);
		}

		if (fadeFromBlack)
		{
			FlxG.camera.fade(FlxColor.BLACK, 1, true);
		}

		trace('VIDEO done');

		new FlxTimer().start(0.3, function(tmr:FlxTimer)
		{
			if (finishCallback != null)
			{
				finishCallback();
			}
			else if (stateCallback != null)
			{
				LoadingState.loadAndSwitchState(stateCallback);
			}

			removeOverlay();
		});
	}

	public function kill()
	{
		if (completed)
			return;
		completed = true;

		stopListening();
		if (bitmap != null)
			bitmap.stop();

		if (finishCallback != null)
		{
			finishCallback();
		}

		removeOverlay();
	}

	function onVLCError()
	{
		if (completed)
			return;
		completed = true;

		if (finishCallback != null)
		{
			finishCallback();
		}
		else if (stateCallback != null)
		{
			LoadingState.loadAndSwitchState(stateCallback);
		}
	}

	function removeOverlay()
	{
		if (overlay != null)
		{
			if (overlay.parent != null)
				overlay.parent.removeChild(overlay);
			overlay = null;
		}
	}

	function stopListening()
	{
		removeSkipButton();
		if (listening)
		{
			FlxG.stage.removeEventListener(Event.ENTER_FRAME, update);
			listening = false;
		}
	}

	function update(e:Event)
	{
		if (completed)
			return;

		// skip: tap the screen, ENTER or the phone's back button (ESCAPE)
		if (FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.ESCAPE || FlxG.mouse.justPressed)
		{
			trySkip();
			if (completed)
				return;
		}

		fitOverlay();
		bitmap.update();

		if (bitmap.finished)
			onVLCComplete();
	}

	function trySkip()
	{
		if (allowSkip)
		{
			if (bitmap.isPlaying)
			{
				onVLCComplete();
			}
		}
	}
}

/**
 * Plays one cutscene's pictures in time with its sound (or with a clock when it has no sound).
 * Only one picture is decoded at a time.
 */
class VideoFrames
{
	public var ok(default, null):Bool = false;
	public var fps(default, null):Float = 15;
	public var frameCount(default, null):Int = 0;
	public var videoWidth(default, null):Int = 1280;
	public var videoHeight(default, null):Int = 720;
	public var canvas(default, null):BitmapData;
	public var isPlaying(default, null):Bool = false;
	public var finished(default, null):Bool = false;

	var dir:String;
	var repeat:Bool;
	var sound:FlxSound;
	#if html5
	/** web: pictures are downloaded while the cutscene plays */
	var downloaded:Map<Int, BitmapData> = new Map();
	var requested:Map<Int, Bool> = new Map();
	var ready:Bool = false;
	var audioPending:Bool = false;
	static inline var AHEAD:Int = 20;
	#end
	var clockStart:Float = 0;
	var pausedAt:Float = -1;
	var shownFrame:Int = -1;
	var zero:Point = new Point(0, 0);

	public function new(videoPath:String, repeat:Bool)
	{
		this.repeat = repeat;

		// assets/videos/bendy/1.mp4 -> assets/videoframes/bendy/1/
		var name = videoPath;
		var at = name.indexOf('videos/');
		if (at != -1)
			name = name.substr(at + 'videos/'.length);
		if (name.endsWith('.mp4'))
			name = name.substr(0, name.length - 4);
		dir = 'assets/videoframes/' + name + '/';
		var infoPath = dir + 'info.txt';
		#if html5
		// web: pictures + sound are plain files next to the page, only the info is preloaded
		dir = 'videoframes/' + name + '/';
		infoPath = 'assets/videoinfo/' + name + '.txt';
		#end

		if (!Assets.exists(infoPath))
			return;

		var info = Assets.getText(infoPath).trim().split(' ');
		fps = Std.parseFloat(info[0]);
		frameCount = Std.parseInt(info[1]);
		videoWidth = Std.parseInt(info[2]);
		videoHeight = Std.parseInt(info[3]);
		var hasAudio = info.length > 4 && info[4] == '1';

		if (frameCount <= 0 || Math.isNaN(fps) || fps <= 0)
			return;

		#if html5
		var pictureWidth = info.length > 6 ? Std.parseInt(info[5]) : 480;
		var pictureHeight = info.length > 6 ? Std.parseInt(info[6]) : 270;
		canvas = new BitmapData(pictureWidth, pictureHeight, false, 0xFF000000);
		shownFrame = 0;
		requestAhead(1);
		if (hasAudio)
		{
			audioPending = true;
			openfl.media.Sound.loadFromFile(dir + 'audio.' + Paths.SOUND_EXT).onComplete(function(loaded)
			{
				sound = new FlxSound().loadEmbedded(loaded, repeat);
				FlxG.sound.list.add(sound);
				audioPending = false;
			}).onError(function(e)
			{
				trace('VIDEO no sound: ' + e);
				audioPending = false;
			});
		}
		ok = true;
		return;
		#end

		var first:BitmapData = loadFrame(1);
		if (first == null)
			return;
		canvas = new BitmapData(first.width, first.height, false, 0xFF000000);
		canvas.copyPixels(first, first.rect, zero);
		first.dispose();
		shownFrame = 1;

		if (hasAudio && Assets.exists(dir + 'audio.' + Paths.SOUND_EXT))
		{
			sound = new FlxSound().loadEmbedded(Assets.getSound(dir + 'audio.' + Paths.SOUND_EXT, false), repeat);
			FlxG.sound.list.add(sound);
		}

		ok = true;
	}

	/* play / pause / resume / stop keep the calls the game makes on the VLC bitmap working */
	public function play()
	{
		isPlaying = true;
		finished = false;
		clockStart = Lib.getTimer();
		#if html5
		if (!ready)
			return;
		#end
		if (sound != null)
			sound.play(true);
	}

	public function pause()
	{
		if (!isPlaying)
			return;
		isPlaying = false;
		pausedAt = Lib.getTimer();
		if (sound != null)
			sound.pause();
	}

	public function resume()
	{
		if (isPlaying || finished)
			return;
		isPlaying = true;
		if (pausedAt >= 0)
			clockStart += Lib.getTimer() - pausedAt;
		pausedAt = -1;
		if (sound != null)
			sound.resume();
	}

	public function stop()
	{
		isPlaying = false;
		if (sound != null)
		{
			sound.stop();
			FlxG.sound.list.remove(sound, true);
			sound.destroy();
			sound = null;
		}
	}

	public function dispose()
	{
		stop();
	}

	public function update()
	{
		if (!ok || !isPlaying)
			return;

		#if html5
		if (!ready)
		{
			// wait for the sound and the first pictures before starting
			if (audioPending || !downloaded.exists(1))
				return;
			ready = true;
			play();
		}
		#end

		var seconds:Float = (Lib.getTimer() - clockStart) / 1000;
		if (sound != null && sound.playing)
			seconds = sound.time / 1000; // stay in sync with the sound

		var frame:Int = Std.int(seconds * fps) + 1;
		if (frame > frameCount)
		{
			if (repeat)
			{
				clockStart = Lib.getTimer();
				if (sound != null && !sound.playing)
					sound.play(true);
				frame = 1;
			}
			else
			{
				isPlaying = false;
				finished = true;
				return;
			}
		}

		if (frame != shownFrame)
		{
			#if html5
			// show the newest downloaded picture up to this point, keep downloading ahead
			requestAhead(frame);
			var best = -1;
			for (i in downloaded.keys())
				if (i <= frame && i > best)
					best = i;
			if (best != -1 && best != shownFrame)
			{
				var picture = downloaded.get(best);
				canvas.copyPixels(picture, picture.rect, zero);
				shownFrame = best;
			}
			for (i in [for (k in downloaded.keys()) k])
			{
				if (i < (best == -1 ? frame : best))
				{
					downloaded.get(i).dispose();
					downloaded.remove(i);
				}
			}
			#else
			var picture:BitmapData = loadFrame(frame);
			if (picture != null)
			{
				canvas.copyPixels(picture, picture.rect, zero);
				picture.dispose();
			}
			shownFrame = frame;
			#end
		}
	}

	#if html5
	function requestAhead(from:Int)
	{
		var last = Std.int(Math.min(frameCount, from + AHEAD));
		for (i in from...last + 1)
		{
			if (requested.exists(i))
				continue;
			requested.set(i, true);
			var index = i;
			BitmapData.loadFromFile(dir + 'f' + StringTools.lpad(Std.string(index), '0', 4) + '.jpg').onComplete(function(bmp:BitmapData)
			{
				if (index >= shownFrame)
					downloaded.set(index, bmp);
				else
					bmp.dispose();
			});
		}
	}
	#end

	function loadFrame(index:Int):BitmapData
	{
		var path = dir + 'f' + StringTools.lpad(Std.string(index), '0', 4) + '.jpg';
		if (!Assets.exists(path))
			return null;
		return Assets.getBitmapData(path, false);
	}
}
#end
