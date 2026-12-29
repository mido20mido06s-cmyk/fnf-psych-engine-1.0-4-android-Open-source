package backend;

#if HSCRIPT_ALLOWED
import psychlua.HScript;
import sys.FileSystem;

class GlobalScript
{
	static var scripts:Array<HScript> = [];

	public static function init()
	{
		FlxG.signals.preStateSwitch.add(close);
		FlxG.signals.postStateSwitch.add(load);
		FlxG.signals.postUpdate.add(function() {
			for (script in scripts)
				if (script.exists('onUpdate'))
					script.call('onUpdate', [FlxG.elapsed]);
		});
	}

	static function load()
	{
		if (Std.isOfType(FlxG.state, states.PlayState)) return;

		var folder:String = Paths.mods('outScripts/');
		if (!FileSystem.exists(folder)) return;

		for (file in FileSystem.readDirectory(folder))
		{
			if (!StringTools.endsWith(file, '.hx')) continue;

			try {
				var script = new HScript(null, folder + file);
				if (script.exists('onCreate'))
					script.call('onCreate');
				scripts.push(script);
			}
			catch (e:Dynamic) {
				trace('Error in ' + file + ': ' + e);
			}
		}
	}

	static function close()
	{
		for (script in scripts) script.destroy();
		scripts = [];
	}
}
#end
