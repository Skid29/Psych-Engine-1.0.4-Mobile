package states;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;

// Cielo, nubes y jardín animados (según la hora)
class GardenBackground extends FlxSpriteGroup
{
	var clouds:Array<FlxSprite> = [];
	var grass:FlxSprite;
	var clock:Float = 0;

	public function new()
	{
		super();
		var hour = Date.now().getHours();
		var folder = 'semanas/nubetarde';
		var sky = 'semanas/cielotarde';
		var ground = 'semanas/cespedtarde';
		if (hour >= 19)
		{
			folder = 'week1/nubenoche'; sky = 'week1/cielonoche'; ground = 'week1/cespednoche';
		}
		else if (hour < 6)
		{
			folder = 'week2/nubeoscuro'; sky = 'week2/cielooscuro'; ground = 'week2/cespedoscuro';
		}
		picture('FONDO/cielo/' + sky, true);
		for (name in ['cuatro', 'tres', 'dos', 'uno']) clouds.push(picture('FONDO/nubes/' + folder + name, false));
		grass = picture('FONDO/cesped/' + ground, true);
		grass.y = 250;
		FlxTween.tween(grass, {y: 0}, 0.7, {ease: FlxEase.backOut});
		scrollFactor.set();
	}

	function picture(path:String, stretch:Bool):FlxSprite
	{
		var s = new FlxSprite().loadGraphic(Paths.image(path));
		if (stretch) s.scale.x = ScreenFit.wide();
		s.antialiasing = ClientPrefs.data.antialiasing;
		add(s);
		return s;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		clock += elapsed;
		for (i in 0...clouds.length)
		{
			clouds[i].x += (14 + i * 7) * elapsed;
			if (clouds[i].x > 900) clouds[i].x = -1200;
		}
		grass.x = Math.sin(clock * 1.2) * 6;
	}
}
