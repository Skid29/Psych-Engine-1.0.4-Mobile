package states;

import flixel.system.scaleModes.FillScaleMode;
import flixel.system.scaleModes.RatioScaleMode;

// Pantalla completa: estira el juego para que no queden bordes negros
class ScreenFit
{
	public static function apply()
	{
		if (ClientPrefs.data.fullScreenStretch) FlxG.scaleMode = new FillScaleMode();
		else FlxG.scaleMode = new RatioScaleMode();
	}
}
