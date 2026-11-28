package;

import flixel.FlxG;
import openfl.media.SoundTransform;
import flixel.tweens.FlxTween;
import openfl.media.Sound;
import openfl.media.SoundChannel;
import openfl.Assets;



/**
 * OpenFL Sound Streamer, only works with the newest Github OpenFL version!
 * @author Smokey
 */
 
class MikuSoundSystem
{
	public var sound:Sound;
	public var channel:SoundChannel;
	var fadeTween:FlxTween;
	var volume:Float = 1;

	public function new()
	{
		sound = new Sound();
	}

	#if html5
	var wantedKey:String;
	var playWhenLoaded:Bool = false;
	#end

	public function loadSound(key:String, cache:Bool = true)
	{
		#if html5
		// web: songs are downloaded on demand, play() waits for the download
		wantedKey = key;
		playWhenLoaded = false;
		sound = null;
		var lib = WebAssets.libraryOf(key);
		var fetch = function()
		{
			if (wantedKey != key || !Assets.exists(key))
				return;
			// one song in memory at a time (the previous preview is freed)
			WebAssets.sounds([key], function()
			{
				if (wantedKey != key || !Assets.cache.hasSound(key))
					return;
				sound = Assets.getMusic(key);
				if (playWhenLoaded)
					play();
			});
		};
		if (lib != null)
			WebAssets.library(lib, fetch);
		else
			fetch();
		#else
		if (sound != null)
			sound = Assets.getMusic(key, cache);
		else
			trace('sound is null dickhead');
		#end
	}

	public function play()
	{
		#if html5
		if (sound == null)
		{
			playWhenLoaded = true;
			return;
		}
		playWhenLoaded = false;
		#end
		channel = sound.play();
		channel.soundTransform = new SoundTransform(volume);
	}

	public function changeVolume(vol:Float)
	{
		if (channel != null)
			channel.soundTransform = new SoundTransform(vol);

		volume = vol;
	}

	public function stop()
	{
		#if html5
		playWhenLoaded = false;
		#end
		if (channel != null)
		{
			channel.stop();
			channel = null;
		}
		else
			trace('No sound found in the channel!');
	}
}
