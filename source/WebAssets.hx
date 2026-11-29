package;

import openfl.utils.Assets;

/**
 * Web build helpers: the songs are not downloaded when the page opens,
 * only the song being played is fetched, and the previous one is dropped from memory
 * (iPhone Safari reloads the page when a tab uses too much memory).
 */
class WebAssets
{
	static var waiting:Map<String, Array<Void->Void>> = new Map();

	/** song files currently kept in memory */
	static var kept:Array<String> = [];

	/**
	 * Makes an asset library known (its file list), then calls `done`.
	 * Unlike Assets.loadLibrary this does NOT download the library's files:
	 * every song is marked "preload", so loading the library would fetch and decode all songs at once.
	 */
	public static function library(name:String, done:Void->Void):Void
	{
		#if html5
		if (lime.utils.Assets.getLibrary(name) != null)
		{
			done();
			return;
		}

		if (waiting.exists(name))
		{
			waiting.get(name).push(done);
			return;
		}

		waiting.set(name, [done]);
		trace('WEB reading file list of ' + name);
		lime.utils.AssetManifest.loadFromFile('manifest/' + name + '.json').onComplete(function(manifest)
		{
			var lib = lime.utils.AssetLibrary.fromManifest(manifest);
			if (lib != null)
				lime.utils.Assets.registerLibrary(name, lib);
			else
				trace('WEB no file list for ' + name);
			finish(name);
		}).onError(function(e)
		{
			trace('WEB file list of ' + name + ' failed: ' + e);
			finish(name);
		});
		#else
		done();
		#end
	}

	/**
	 * Downloads the given song sounds one after another (skipping missing ones), then calls `done`.
	 * Song sounds from before that are not in this list are removed from memory first.
	 */
	public static function sounds(paths:Array<String>, done:Void->Void):Void
	{
		#if html5
		for (old in kept.copy())
		{
			if (paths.indexOf(old) == -1)
			{
				Assets.cache.removeSound(old);
				kept.remove(old);
				trace('WEB freed ' + old);
			}
		}

		var left = paths.copy();
		function next()
		{
			if (left.length == 0)
			{
				done();
				return;
			}

			var path = left.shift();
			if (!Assets.exists(path) || Assets.cache.hasSound(path))
			{
				next();
				return;
			}

			trace('WEB downloading ' + path);
			Assets.loadSound(path).onComplete(function(_)
			{
				if (kept.indexOf(path) == -1)
					kept.push(path);
				next();
			}).onError(function(e)
			{
				trace('WEB could not download ' + path + ': ' + e);
				next();
			});
		}
		next();
		#else
		done();
		#end
	}

	/** "songs:assets/songs/x/Inst.mp3" -> "songs" (null for the default library). */
	public static function libraryOf(path:String):String
	{
		var at = path.indexOf(':');
		return at == -1 ? null : path.substr(0, at);
	}

	static function finish(name:String)
	{
		var calls = waiting.get(name);
		waiting.remove(name);
		if (calls != null)
			for (call in calls)
				call();
	}
}
