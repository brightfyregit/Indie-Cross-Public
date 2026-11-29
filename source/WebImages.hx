package;

/**
 * Web build: images bigger than 4096 px are stored at half size (iPhone Safari memory).
 * The build writes their names to assets/data/web-half-size.txt; Flixel's FlxGraphic / FlxFrame
 * (patched copies in source/flixel) draw them back at their original size.
 */
class WebImages
{
	static var halfSize:Map<String, Bool>;

	/** 2 for an image stored at half size, otherwise 1. */
	public static function scaleFor(key:String):Float
	{
		#if html5
		if (key == null)
			return 1;

		if (halfSize == null)
		{
			var list = "assets/data/web-half-size.txt";
			if (!openfl.utils.Assets.exists(list))
				return 1; // game data not ready yet (loading screen images are small anyway)
			halfSize = new Map();
			{
				for (line in openfl.utils.Assets.getText(list).split("\n"))
				{
					line = StringTools.trim(line);
					if (line != "")
						halfSize.set(line, true);
				}
			}
			trace("WEB half-size images: " + Lambda.count(halfSize));
		}

		// "shared:assets/shared/images/x.png" -> "assets/shared/images/x.png"
		var path = key;
		var colon = path.indexOf(":");
		if (colon != -1)
			path = path.substr(colon + 1);
		return halfSize.exists(path) ? 2 : 1;
		#else
		return 1;
		#end
	}
}
