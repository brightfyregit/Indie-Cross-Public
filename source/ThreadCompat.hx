package;

/**
 * sys.thread.Thread on native builds; on the web (no threads) the work just runs now.
 */
class ThreadCompat
{
	public static function create(job:Void->Void):Void
	{
		#if sys
		sys.thread.Thread.create(job);
		#else
		job();
		#end
	}
}
