package states;

import flixel.FlxG;

// Pantalla completa real: las cámaras muestran más a los lados, sin estirar
class ScreenFit
{
	static var hooked:Bool = false;
	static var changed:Bool = false;

	public static function apply()
	{
		if (hooked) return;
		hooked = true;
		FlxG.signals.preDraw.add(update);
	}

	static function update()
	{
		var on = ClientPrefs.data.fullScreenStretch;
		if (!on && !changed) return;
		for (cam in FlxG.cameras.list)
		{
			var size = on ? 2 : 1;
			cam.flashSprite.scaleX = cam.flashSprite.scaleY = size;
			cam.setScale(cam.zoom / size, cam.zoom / size);
		}
		changed = on;
	}

	// Cuánto se ve de más a cada lado (en píxeles del juego)
	public static function extra():Float
	{
		if (!ClientPrefs.data.fullScreenStretch) return 0;
		return Math.max(0, (FlxG.stage.stageWidth / FlxG.scaleMode.scale.x - 1280) / 2);
	}

	public static function wide():Float
		return (1280 + extra() * 2) / 1280;
}
