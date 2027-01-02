package states.stages;

import flixel.FlxSprite;
import openfl.display.BitmapData;
import openfl.display.BlendMode;
import openfl.utils.AssetType;
import states.ShaderSky;
import states.ScreenFit;

// Stage del jardín: atardecer, noche y noche lluviosa
class CrackStage extends BaseStage
{
	// Cámara: menos zoom = personajes más pequeños
	static inline var ZOOM:Float = 0.63;
	static inline var CX:Float = 660;
	static inline var CY:Float = 450;

	// Posiciones en pantalla (1280x720), como en tu foto
	static inline var DAD_X:Float = 309;
	static inline var BF_X:Float = 972;
	static inline var FEET:Float = 632;

	static final TINT:Array<Int> = [0xFFFFFFFF, 0xFF7C84C4, 0xFF5E70A8]; // fondo
	static final CHAR_TINT:Array<Int> = [0xFFFFFFFF, 0xFFAAB0E0, 0xFF93A4D8]; // personajes

	var folder:String;
	var size:Float = 1;
	var centerX:Float = 800;
	var centerY:Float = 450;
	var art:Array<FlxSprite> = [];
	var swaying:Array<FlxSprite> = [];
	var skies:Array<ShaderSky> = [];
	var sunPicture:FlxSprite;
	var clock:Float = 0;
	var weather:Int = 0; // 0 atardecer, 1 noche, 2 lluvia

	// Destello del sol
	var sunX:Float = 0;
	var sunY:Float = 0;
	var glow:Array<FlxSprite> = [];
	var flares:Array<FlxSprite> = [];
	// distancia desde el sol, tamaño, color, alpha, ¿aro?
	static final FLARES:Array<Array<Float>> = [
		[0.38, 0.22, 0xFFD27A, 0.30, 0], [0.62, 0.48, 0x9FE8C0, 0.13, 0], [0.80, 0.14, 0xFFF0B0, 0.40, 0],
		[1.12, 1.00, 0xFFB070, 0.17, 1], [1.38, 0.34, 0x9CC8FF, 0.17, 0], [1.72, 0.85, 0xFFC060, 0.11, 0]
	];

	// Lluvia
	var drops:Array<FlxSprite> = [];
	var splashes:Array<FlxSprite> = [];
	var rainSound:FlxSound;
	var thunderIn:Float = 2;

	override function create()
	{
		var wide = ClientPrefs.data.fullScreenStretch;
		folder = wide ? 'stages/crack/wide/' : 'stages/crack/normal/';
		defaultCamZoom = ZOOM;
		// Un poco más grande que la pantalla para que no se vean los bordes
		if (wide)
		{
			centerX = 826;
			centerY = 360;
			size = Math.max(1, (1280 + ScreenFit.extra() * 2) / 1652) * 1.08 / ZOOM;
		}
		else size = 0.8 * 1.08 / ZOOM;

		// Los tres cielos se preparan al empezar: así el cambio no da tirones
		for (theme in [1, 2, 4])
		{
			var sky = new ShaderSky(theme);
			sky.screenSky = true;
			sky.visible = skies.length == 0;
			skies.push(sky);
			add(sky);
		}
		sunPicture = picture('sol', 0.85);
		picture('arboles', 0.94);
		picture('jardin', 1);
		plant('hoja1', wide ? 383 : 323, wide ? 718 : 812);
		plant('hoja2', wide ? 644 : 598, wide ? 712 : 799);
		plant('hoja3', wide ? 1391 : 1336, wide ? 670 : 821);
		plant('hojascentro', wide ? 988 : 962, wide ? 718 : 898);

		sunX = CX + ((wide ? 815 : 790) - centerX) * size;
		sunY = CY + ((wide ? 450 : 520) - centerY) * size;
		Paths.sound('lluvia');
	}

	override function createPost()
	{
		var wide = ClientPrefs.data.fullScreenStretch;
		plant('hojasizquierda', 107, wide ? 718 : 898);
		plant('hojasderecha', wide ? 1542 : 1510, wide ? 718 : 898);

		// Personajes en su sitio
		if (gf != null) gfGroup.visible = false;
		standAt(dad, dadGroup, DAD_X);
		standAt(boyfriend, boyfriendGroup, BF_X);

		makeGlow();
		makeRain();

		@:privateAccess PlayState.instance.isCameraOnForcedPos = true;
		camFollow.setPosition(CX, CY);
		camGame.zoom = ZOOM;
		camGame.focusOn(camFollow.getPosition());
	}

	function standAt(who:objects.Character, group:flixel.group.FlxSpriteGroup, screenX:Float)
	{
		var middle = who.x - who.offset.x + who.frameWidth * who.scale.x / 2;
		var bottom = who.y - who.offset.y + who.frameHeight * who.scale.y;
		group.x += CX + (screenX - 640) / ZOOM - middle;
		group.y += CY + (FEET - 360) / ZOOM - bottom;
	}

	function picture(name:String, scroll:Float):FlxSprite
	{
		var s = new FlxSprite().loadGraphic(Paths.image(folder + name));
		s.antialiasing = ClientPrefs.data.antialiasing;
		s.scrollFactor.set(scroll, scroll);
		place(s);
		add(s);
		art.push(s);
		return s;
	}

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

	// ---------- Destello del sol ----------

	static function lightBitmap(width:Int, height:Int, kind:Int):BitmapData
	{
		var bitmap = new BitmapData(width, height, true, 0);
		var cx = width / 2;
		var cy = height / 2;
		for (y in 0...height)
			for (x in 0...width)
			{
				var dx = (x - cx) / cx;
				var dy = (y - cy) / cy;
				var d = Math.sqrt(dx * dx + dy * dy);
				if (d >= 1) continue;
				var a:Float = switch (kind)
				{
					case 0: (1 - d) * (1 - d); // brillo
					case 1: Math.pow(Math.max(0, Math.cos(Math.atan2(dy, dx) * 9)), 6) * (1 - d); // rayos
					case 2: d < 0.8 ? 0.7 : (1 - d) * 3.5; // reflejo
					default: Math.max(0, 1 - Math.abs(d - 0.85) / 0.12); // aro
				}
				bitmap.setPixel32(x, y, Std.int(Math.min(1, a) * 255) << 24 | 0xFFFFFF);
			}
		return bitmap;
	}

	function light(bitmap:BitmapData, scale:Float, color:Int, alpha:Float):FlxSprite
	{
		var s = new FlxSprite().loadGraphic(bitmap);
		s.scale.set(scale, scale);
		s.color = color;
		s.alpha = alpha;
		s.blend = BlendMode.ADD;
		return s;
	}

	function center(s:FlxSprite, x:Float, y:Float)
		s.setPosition(x - s.frameWidth / 2, y - s.frameHeight / 2);

	function makeGlow()
	{
		var soft = lightBitmap(256, 256, 0);
		var rays = lightBitmap(256, 256, 1);
		var disc = lightBitmap(128, 128, 2);
		var ring = lightBitmap(256, 256, 3);
		glow = [
			light(soft, 7 / ZOOM * 0.6, 0xFFC070, 0.30),
			light(rays, 3.4, 0xFFE6B0, 0.28),
			light(rays, 2.6, 0xFFD890, 0.18),
			light(soft, 1.6, 0xFFF4D0, 0.75)
		];
		for (s in glow)
		{
			s.scrollFactor.set(0.85, 0.85);
			center(s, sunX, sunY);
			add(s);
		}
		// Los reflejos son del lente: van en la pantalla, detrás de las flechas
		for (f in FLARES)
		{
			var s = light(f[4] == 1 ? ring : disc, f[1] * (f[4] == 1 ? 1 : 2), Std.int(f[2]), f[3]);
			s.cameras = [camHUD];
			s.scrollFactor.set();
			insert(0, s);
			flares.push(s);
		}
	}

	function moveFlares()
	{
		var zoom = camGame.zoom;
		var x = (sunX - camGame.scroll.x * 0.85 - 640) * zoom + 640;
		var y = (sunY - camGame.scroll.y * 0.85 - 360) * zoom + 360;
		for (i in 0...flares.length)
		{
			var distance = FLARES[i][0];
			center(flares[i], x + (640 - x) * distance, y + (360 - y) * distance);
		}
	}

	// ---------- Clima ----------

	function makeRain()
	{
		for (i in 0...90)
		{
			var depth = i % 3;
			var drop = new FlxSprite(FlxG.random.int(-250, 1620), FlxG.random.int(-60, 720));
			drop.makeGraphic(1 + depth, 14 + depth * 14, 0xFFBFD2FF);
			drop.angle = 11;
			drop.alpha = 0.22 + depth * 0.16;
			drop.cameras = [camHUD];
			drop.visible = false;
			insert(0, drop);
			drops.push(drop);
		}
		for (i in 0...16)
		{
			var splash = new FlxSprite().makeGraphic(26, 5, 0xFFCFE0FF);
			splash.alpha = 0;
			splash.cameras = [camHUD];
			insert(0, splash);
			splashes.push(splash);
		}
	}

	function setWeather(value:Int)
	{
		if (value == weather) return;
		weather = value;
		camGame.flash(value == 2 ? 0xFFBFD4FF : 0xFF8890D0, 0.9);
		for (i in 0...skies.length) skies[i].visible = i == value;
		for (s in art) s.color = TINT[value];
		sunPicture.visible = value == 0;
		for (s in glow) s.visible = value == 0;
		for (s in flares) s.visible = value == 0;
		for (who in [boyfriend, dad])
			if (who != null) who.color = CHAR_TINT[value];
		for (drop in drops) drop.visible = value == 2;
		if (rainSound != null)
		{
			rainSound.stop();
			rainSound = null;
		}
		if (value == 2 && Paths.fileExists('sounds/lluvia.ogg', AssetType.SOUND))
			rainSound = FlxG.sound.play(Paths.sound('lluvia'), 0.4, true);
	}

	// El script "clima.lua" manda el evento Clima con "noche" o "lluvia"
	override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
	{
		if (eventName != 'Clima') return;
		setWeather(value1 == 'lluvia' ? 2 : value1 == 'noche' ? 1 : 0);
	}

	override function sectionHit()
	{
		var section = PlayState.SONG.notes[curSection];
		if (section != null) camFollow.x = CX + (section.mustHitSection ? 28 : -28);
	}

	override function openSubState(SubState:flixel.FlxSubState)
	{
		if (paused && rainSound != null) rainSound.pause();
	}

	override function closeSubState()
	{
		if (rainSound != null) rainSound.resume();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		clock += elapsed;
		for (i in 0...swaying.length)
			swaying[i].angle = Math.sin(clock * (1.1 + i * 0.13) + i * 1.7) * 2.5;

		if (weather == 0 && glow.length > 0)
		{
			var pulse = Math.sin(clock * 1.6);
			glow[1].angle = clock * 2.5;
			glow[2].angle = 20 - clock * 3.5;
			glow[1].alpha = 0.28 + pulse * 0.06;
			glow[3].alpha = 0.75 + pulse * 0.06;
			moveFlares();
		}
		if (weather != 2) return;

		for (i in 0...drops.length)
		{
			var drop = drops[i];
			var speed = 650 + (i % 3) * 320 + (i % 5) * 40;
			drop.x -= speed * 0.19 * elapsed;
			drop.y += speed * elapsed;
			if (drop.y > 720) drop.setPosition(FlxG.random.int(-150, 1720), FlxG.random.int(-160, -40));
		}
		for (splash in splashes)
		{
			splash.alpha -= elapsed * 2.5;
			if (splash.alpha > 0 || !FlxG.random.bool(6)) continue;
			splash.setPosition(FlxG.random.int(-200, 1450), FlxG.random.int(600, 712));
			splash.alpha = 0.6;
		}
		thunderIn -= elapsed;
		if (thunderIn <= 0)
		{
			thunderIn = FlxG.random.float(5, 10);
			camGame.flash(0x88C8D8FF, 0.5);
			var name = 'trueno' + FlxG.random.int(1, 3);
			if (Paths.fileExists('sounds/' + name + '.ogg', AssetType.SOUND)) FlxG.sound.play(Paths.sound(name), 0.8);
		}
	}

	override function destroy()
	{
		if (rainSound != null) rainSound.stop();
		super.destroy();
	}
}
