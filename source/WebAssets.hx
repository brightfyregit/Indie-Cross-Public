package;

import openfl.utils.Assets;

/**
 * Web build helpers: the songs are not downloaded when the page opens,
 * they are fetched the first time they are needed.
 */
class WebAssets
{
	static var waiting:Map<String, Array<Void->Void>> = new Map();

	/** Makes sure an asset library is loaded, then calls `done` (also when loading failed). */
	public static function library(name:String, done:Void->Void):Void
	{
		#if html5
		if (Assets.getLibrary(name) != null)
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
		trace('WEB loading library ' + name);
		Assets.loadLibrary(name).onComplete(function(_)
		{
			finish(name);
		}).onError(function(e)
		{
			trace('WEB library ' + name + ' failed: ' + e);
			finish(name);
		});
		#else
		done();
		#end
	}

	/** Downloads the given sounds one after another (skipping missing ones), then calls `done`. */
	public static function sounds(paths:Array<String>, done:Void->Void):Void
	{
		#if html5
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
			Assets.loadSound(path).onComplete(function(_) next()).onError(function(e)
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
