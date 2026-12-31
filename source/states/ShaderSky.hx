package states;

import flixel.FlxSprite;
import flixel.system.FlxAssets.FlxShader;
import openfl.display.BitmapData;
import openfl.utils.AssetType;

// Cielo y nubes en perspectiva. Temas: 0 día, 1 atardecer, 2 noche, 3 lluvia
class ShaderSky extends FlxSprite
{
	static var noise:BitmapData;

	// arriba, horizonte, nube, centro de la nube
	static final COLORS:Array<Array<Int>> = [
		[0x4FA4F5, 0x8ECDFF, 0xFFFFFF, 0x5E95F5],
		[0x7A3D8F, 0xFF8A6A, 0xFFE3C4, 0xE0688C],
		[0x150A33, 0x4A1F7A, 0x8E72C8, 0x3B2478],
		[0x0D0B18, 0x2A2440, 0x6A6488, 0x2F2A48]
	];
	// cubierta de nubes (menor = más), sol o luna, estrellas
	static final EXTRA:Array<Array<Float>> = [[0.56, 1, 0], [0.55, 0.9, 0], [0.57, 0.8, 1], [0.43, 0, 0]];

	var sky:SkyShader;
	var theme:Int;
	var now:Array<Float> = [];
	var time:Float = 0;
	var shownFrames:Int = 0;

	// Si el juego se cerró la vez anterior al usar el shader, se apaga solo
	public static function enabled():Bool
	{
		if (!ClientPrefs.data.shaderMenu || !ClientPrefs.data.shaders) return false;
		if (FlxG.save.data.skyTrying == true)
		{
			FlxG.save.data.skyTrying = false;
			FlxG.save.flush();
			ClientPrefs.data.shaderMenu = false;
			ClientPrefs.saveSettings();
			return false;
		}
		return Paths.fileExists('images/MENUORIGINS/cesped.png', AssetType.IMAGE);
	}

	public function new(theme:Int)
	{
		super();
		makeGraphic(1280, 720, FlxColor.WHITE, true);
		scale.x = ScreenFit.wide();
		if (noise == null) noise = makeNoise();
		sky = new SkyShader();
		sky.uNoise.input = noise;
		sky.uNoise.filter = LINEAR;
		shader = sky;
		this.theme = theme;
		now = values(theme);
		apply();
		FlxG.save.data.skyTrying = true;
		FlxG.save.flush();
	}

	public function setTheme(value:Int)
	{
		theme = value;
	}

	static function values(theme:Int):Array<Float>
	{
		var list:Array<Float> = [];
		for (color in COLORS[theme])
		{
			list.push(((color >> 16) & 255) / 255);
			list.push(((color >> 8) & 255) / 255);
			list.push((color & 255) / 255);
		}
		return list.concat(EXTRA[theme]);
	}

	// Ruido repetible calculado una sola vez: así el shader hace muy poco trabajo
	static function makeNoise():BitmapData
	{
		var size = 256;
		var cells = 16;
		var grid = [for (i in 0...cells * cells) FlxG.random.float()];
		var bitmap = new BitmapData(size, size, false, 0);
		for (y in 0...size)
			for (x in 0...size)
			{
				var sum:Float = 0;
				var weight:Float = 0.62;
				var total = cells;
				for (octave in 0...3)
				{
					var n = 4 << octave; // celdas por lado
					var fx = x * n / size;
					var fy = y * n / size;
					var ix = Std.int(fx);
					var iy = Std.int(fy);
					var tx = fx - ix;
					var ty = fy - iy;
					tx = tx * tx * (3 - 2 * tx);
					ty = ty * ty * (3 - 2 * ty);
					var a = grid[(iy % n) * cells + ix % n];
					var b = grid[(iy % n) * cells + (ix + 1) % n];
					var c = grid[((iy + 1) % n) * cells + ix % n];
					var d = grid[((iy + 1) % n) * cells + (ix + 1) % n];
					sum += (a + (b - a) * tx + (c - a) * ty + (a - b - c + d) * tx * ty) * weight;
					weight *= 0.42;
				}
				var soft = Std.int(Math.min(1, sum) * 255);
				var grain = FlxG.random.int(0, 255); // para las estrellas
				bitmap.setPixel(x, y, (soft << 16) | (grain << 8));
			}
		return bitmap;
	}

	function apply()
	{
		sky.uTop.value = [now[0], now[1], now[2]];
		sky.uLow.value = [now[3], now[4], now[5]];
		sky.uCloud.value = [now[6], now[7], now[8]];
		sky.uCore.value = [now[9], now[10], now[11]];
		sky.uMix.value = [now[12], now[13], now[14]];
		sky.uTime.value = [time];
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		time = (time + elapsed) % 2000;
		var goal = values(theme);
		var step = Math.min(1, elapsed * 3);
		for (i in 0...now.length) now[i] += (goal[i] - now[i]) * step;
		apply();
		if (shownFrames < 45 && ++shownFrames == 45) safe();
	}

	static function safe()
	{
		FlxG.save.data.skyTrying = false;
		FlxG.save.flush();
	}

	override function destroy()
	{
		safe();
		super.destroy();
	}
}

private class SkyShader extends FlxShader
{
	@:glFragmentSource('
		#pragma header
		uniform sampler2D uNoise;
		uniform float uTime;
		uniform vec3 uTop;
		uniform vec3 uLow;
		uniform vec3 uCloud;
		uniform vec3 uCore;
		uniform vec3 uMix;

		float n(vec2 p)
		{
			return texture2D(uNoise, fract(p)).r;
		}

		void main()
		{
			vec2 uv = openfl_TextureCoordv;
			float h = max(0.87 - uv.y, 0.0);
			vec3 color = mix(uLow, uTop, clamp(h * 1.25, 0.0, 1.0));

			// Estrellas
			if (uMix.z > 0.05 && h > 0.2)
			{
				float s = texture2D(uNoise, fract(uv * vec2(5.0, 2.8125))).g;
				color += vec3(smoothstep(0.985, 1.0, s)) * uMix.z;
			}

			// Sol o luna
			float d = length((uv - vec2(0.60, 0.17)) * vec2(1.7778, 1.0));
			color += vec3(1.0, 0.97, 0.85) * (1.0 - smoothstep(0.040, 0.046, d)) * uMix.y;
			color += vec3(1.0, 0.95, 0.80) * max(0.0, 0.16 - d) * 1.6 * uMix.y;

			// Perspectiva: cerca del horizonte las nubes son pequeñas y lentas
			float depth = 1.0 / (h + 0.16);
			vec2 p = vec2((uv.x - 0.5) * depth * 0.62 + uTime * 0.006, depth * 0.34);
			float v = n(p * 0.75) * 0.72 + n(p * 1.9 + vec2(0.3, 0.7)) * 0.21 + n(p * 6.0) * 0.07;

			float cover = smoothstep(uMix.x, uMix.x + 0.025, v) * smoothstep(0.02, 0.14, h);
			float core = smoothstep(uMix.x + 0.02, uMix.x + 0.14, v);
			color = mix(color, mix(uCloud, uCore, core), cover);

			gl_FragColor = vec4(color, 1.0) * openfl_Alphav;
		}
	')
	public function new()
	{
		super();
	}
}
