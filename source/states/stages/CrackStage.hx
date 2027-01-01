package states.stages;

import flixel.FlxSprite;
import states.ShaderSky;
import states.ScreenFit;

// Stage del jardín al atardecer (cielo animado, sol, árboles, jardín y hojas)
class CrackStage extends BaseStage
{
	// Centro del escenario en el mundo
	static inline var CX:Float = 660;
	static inline var CY:Float = 450;

	var folder:String;
	var size:Float = 1.15;
	var centerX:Float = 800;
	var centerY:Float = 450;
	var swaying:Array<FlxSprite> = [];
	var clock:Float = 0;

	override function create()
	{
		var wide = ClientPrefs.data.fullScreenStretch;
		folder = wide ? 'stages/crack/wide/' : 'stages/crack/normal/';
		if (wide)
		{
			centerX = 826;
			centerY = 360;
			var visible = (1280 + ScreenFit.extra() * 2) / 0.8;
			size = Math.max(1.35, (visible + 180) / 1652);
		}

		var sky = new ShaderSky(4);
		sky.screenSky = true; // se queda fijo detrás de todo
		add(sky);
		picture('sol', 0.85);
		picture('arboles', 0.94);
		picture('jardin', 1);
		// hoja, base del tallo (en la imagen)
		plant('hoja1', wide ? 383 : 323, wide ? 718 : 812);
		plant('hoja2', wide ? 644 : 598, wide ? 712 : 799);
		plant('hoja3', wide ? 1391 : 1336, wide ? 670 : 821);
		plant('hojascentro', wide ? 988 : 962, wide ? 718 : 898);
	}

	override function createPost()
	{
		// Las matas grandes van delante de los personajes
		var wide = ClientPrefs.data.fullScreenStretch;
		plant('hojasizquierda', 107, wide ? 718 : 898);
		plant('hojasderecha', wide ? 1542 : 1510, wide ? 718 : 898);

		// Cámara casi fija para que nunca se vean los bordes
		@:privateAccess PlayState.instance.isCameraOnForcedPos = true;
		camFollow.setPosition(CX, CY);
		camGame.focusOn(camFollow.getPosition());
	}

	function picture(name:String, scroll:Float):FlxSprite
	{
		var s = new FlxSprite().loadGraphic(Paths.image(folder + name));
		s.antialiasing = ClientPrefs.data.antialiasing;
		s.scrollFactor.set(scroll, scroll);
		place(s);
		add(s);
		return s;
	}

	// Coloca la imagen completa centrada, escalando alrededor de su origen
	function place(s:FlxSprite)
	{
		s.scale.set(size, size);
		s.x = CX + (s.origin.x - centerX) * size - s.origin.x;
		s.y = CY + (s.origin.y - centerY) * size - s.origin.y;
	}

	function plant(name:String, baseX:Float, baseY:Float)
	{
		var s = picture(name, 1);
		s.origin.set(baseX, baseY);
		place(s);
		swaying.push(s);
	}

	override function sectionHit()
	{
		var section = PlayState.SONG.notes[curSection];
		if (section != null) camFollow.x = CX + (section.mustHitSection ? 60 : -60);
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		clock += elapsed;
		// Balanceo suave, cada mata a su ritmo
		for (i in 0...swaying.length)
			swaying[i].angle = Math.sin(clock * (1.1 + i * 0.13) + i * 1.7) * 2.5;
	}
}
