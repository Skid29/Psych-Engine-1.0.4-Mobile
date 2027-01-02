package states;

import flixel.FlxSprite;
import openfl.display.BitmapData;
import openfl.utils.AssetType;

// Cielo y nubes en perspectiva SIN shader: se dibujan una vez y luego solo se mueven.
// Temas: 0 día, 1 atardecer, 2 noche, 3 lluvia
class ShaderSky extends FlxSprite
{
	// arriba, horizonte, nube, centro de la nube
	static final COLORS:Array<Array<Int>> = [
		[0x4FA4F5, 0x8ECDFF, 0xFFFFFF, 0x6A9CF5],
		[0x5E6FC2, 0xFFC27E, 0xFFEBCB, 0xF0978C],
		[0x150A33, 0x4A1F7A, 0x8E72C8, 0x4A3090],
		[0x161B30, 0x4B5878, 0x8791AE, 0x353E5E],
		[0x081030, 0x213E78, 0x556FA6, 0x1E2E58] // noche azul de tormenta
	];
	// altura, posición Y, tamaño de nube X, tamaño Y, velocidad
	static final LAYERS:Array<Array<Float>> = [
		[110, 440, 44, 14, 4],
		[150, 270, 80, 32, 9],
		[200, -20, 130, 70, 17]
	];

	public var screenSky:Bool = false; // cielo de un stage: fijo en la pantalla y sin sol propio
	var back:FlxSprite;
	var sun:FlxSprite;
	var bands:Array<FlxSprite> = [];
	var offsets:Array<Float> = [0, 300, 700];
	var theme:Int = -1;

	public static function enabled():Bool
		return ClientPrefs.data.shaderMenu && Paths.fileExists('images/MENUORIGINS/cesped.png', AssetType.IMAGE);

	public function new(theme:Int)
	{
		super();
		back = new FlxSprite();
		sun = new FlxSprite(700, 55);
		for (i in 0...3) bands.push(new FlxSprite(0, LAYERS[i][1]));
		setTheme(theme);
	}

	public function setTheme(value:Int)
	{
		if (value == theme) return;
		theme = value;
		drawSky();
		drawSun();
		for (i in 0...3) drawBand(i);
	}

	static inline function smooth(a:Float, b:Float, v:Float):Float
	{
		var t = Math.max(0, Math.min(1, (v - a) / (b - a)));
		return t * t * (3 - 2 * t);
	}

	static function mix(a:Int, b:Int, t:Float):Int
	{
		var r = Std.int((a >> 16 & 255) + ((b >> 16 & 255) - (a >> 16 & 255)) * t);
		var g = Std.int((a >> 8 & 255) + ((b >> 8 & 255) - (a >> 8 & 255)) * t);
		var bl = Std.int((a & 255) + ((b & 255) - (a & 255)) * t);
		return r << 16 | g << 8 | bl;
	}

	// Ruido que se repite en X cada "period" celdas, para que las nubes no tengan cortes
	static function noise(grid:Array<Float>, x:Float, y:Float, period:Int):Float
	{
		var ix = Std.int(x);
		var iy = Std.int(y);
		var tx = x - ix;
		var ty = y - iy;
		tx = tx * tx * (3 - 2 * tx);
		ty = ty * ty * (3 - 2 * ty);
		var x0 = ix % period;
		var x1 = (ix + 1) % period;
		var y0 = (iy % 64) * 256;
		var y1 = ((iy + 1) % 64) * 256;
		var a = grid[y0 + x0];
		var b = grid[y0 + x1];
		var c = grid[y1 + x0];
		var d = grid[y1 + x1];
		return a + (b - a) * tx + (c - a) * ty + (a - b - c + d) * tx * ty;
	}

	function show(sprite:FlxSprite, bitmap:BitmapData, size:Float)
	{
		sprite.loadGraphic(bitmap, false, 0, 0, true);
		sprite.scale.set(size, size);
		sprite.updateHitbox();
		sprite.antialiasing = true;
	}

	function drawSky()
	{
		var bitmap = new BitmapData(320, 180, false, 0);
		var colors = COLORS[theme];
		for (y in 0...180)
		{
			var color = mix(colors[1], colors[0], Math.max(0, Math.min(1, (150 - y) / 140)));
			for (x in 0...320)
				bitmap.setPixel(x, y, (theme == 2) && y < 130 && FlxG.random.bool(0.25) ? 0xFFFFFF : color);
		}
		show(back, bitmap, 4);
		back.scale.x = 4 * ScreenFit.wide();
		back.x = 0; // crece igual hacia los dos lados
	}

	function drawSun()
	{
		var bitmap = new BitmapData(160, 160, true, 0);
		var light = theme == 2 ? 0xF2F0FF : 0xFFF6D0;
		if (theme < 3)
			for (y in 0...160)
				for (x in 0...160)
				{
					var d = Math.sqrt((x - 80) * (x - 80) + (y - 80) * (y - 80));
					var alpha = d < 30 ? 1.0 : Math.max(0, 1 - (d - 30) / 50) * 0.4;
					if (alpha > 0) bitmap.setPixel32(x, y, Std.int(alpha * 255) << 24 | light);
				}
		show(sun, bitmap, 1);
	}

	function drawBand(index:Int)
	{
		var layer = LAYERS[index];
		var width = 640;
		var height = Std.int(layer[0]);
		var bitmap = new BitmapData(width, height, true, 0);
		var grid = [for (i in 0...64 * 256) FlxG.random.float()];
		var period = Std.int(Math.max(2, Math.round(width / (layer[2] / 2 * 2))));
		var cellX = width / period;
		var cover = theme >= 3 ? 0.43 : 0.57;
		for (y in 0...height)
		{
			// Las nubes se desvanecen en los bordes de su franja
			var fade = Math.sin(Math.PI * (y + 0.5) / height);
			var limit = cover + (1 - fade) * 0.3;
			var ny = y / layer[3];
			for (x in 0...width)
			{
				var nx = x / cellX;
				var v = noise(grid, nx, ny, period) * 0.68
					+ noise(grid, nx * 3, ny * 3 + 7, period * 3) * 0.24
					+ noise(grid, nx * 9, ny * 9 + 19, period * 9) * 0.08;
				var alpha = smooth(limit, limit + 0.025, v);
				if (alpha <= 0) continue;
				var color = mix(COLORS[theme][2], COLORS[theme][3], smooth(limit + 0.03, limit + 0.16, v));
				bitmap.setPixel32(x, y, Std.int(alpha * 255) << 24 | color);
			}
		}
		show(bands[index], bitmap, 2);
		bands[index].y = layer[1];
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		for (i in 0...3) offsets[i] = (offsets[i] + LAYERS[i][4] * elapsed) % 1280;
	}

	override function draw()
	{
		back.cameras = sun.cameras = cameras;
		back.alpha = sun.alpha = alpha; // para fundir un cielo sobre otro
		fixed(back);
		if (!screenSky) sun.draw();
		else if (theme == 2) fixed(sun); // la luna en la noche del stage
		for (i in 0...3)
		{
			var band = bands[i];
			band.cameras = cameras;
			band.alpha = alpha;
			// Tres copias seguidas cubren también la pantalla completa
			for (copy in -2...2) // con dos a la izquierda no quedan cortes
			{
				band.x = offsets[i] + copy * 1280;
				fixed(band);
			}
		}
	}

	// En un stage la cámara tiene zoom: se compensa para que el cielo llene la pantalla
	function fixed(s:FlxSprite)
	{
		if (!screenSky)
		{
			s.draw();
			return;
		}
		var zoom = 1.03 / FlxG.camera.zoom;
		var x = s.x;
		var y = s.y;
		var sx = s.scale.x;
		var sy = s.scale.y;
		var left = x - s.offset.x + s.origin.x * (1 - sx);
		var top = y - s.offset.y + s.origin.y * (1 - sy);
		s.scrollFactor.set();
		s.scale.set(sx * zoom, sy * zoom);
		s.x = 640 + (left - 640) * zoom + s.offset.x - s.origin.x * (1 - sx * zoom);
		s.y = 360 + (top - 360) * zoom + s.offset.y - s.origin.y * (1 - sy * zoom);
		s.draw();
		s.x = x;
		s.y = y;
		s.scale.set(sx, sy);
	}

	override function destroy()
	{
		back.destroy();
		sun.destroy();
		for (band in bands) band.destroy();
		super.destroy();
	}
}
