package states;

import flixel.FlxSprite;
import flixel.text.FlxText;
import openfl.utils.AssetType;

// Cosas que comparten el menú y el Freeplay
class RecoveredBase extends MusicBeatState
{
	// Nube de la transición entre menú y Freeplay
	public static var cloudPath:String = null;
	public static var cloudColor:String = 'FC9681';
	public static var cloudX:Float = 621;
	public static var cloudY:Float = 365;

	var hit:Float = 0; // fuerza de la música (0 a 1)
	var clock:Float = 0;

	override function create()
	{
		PlayState.isStoryMode = false;
		persistentUpdate = true;
		Mods.loadTopMod();
		FlxG.mouse.visible = false;
		super.create();
	}

	function pic(path:String, x:Float = 0, y:Float = 0):FlxSprite
	{
		var s = new FlxSprite(x, y);
		if (path != null) s.loadGraphic(Paths.image(path));
		s.antialiasing = ClientPrefs.data.antialiasing;
		add(s);
		return s;
	}

	function txt(value:String, x:Float, y:Float, width:Float, size:Int, font:String = 'Loading.ttf'):FlxText
	{
		var t = new FlxText(x, y, width, value, size);
		t.setFormat(Paths.font(font), size, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		t.borderSize = 3;
		add(t);
		return t;
	}

	function hex(value:String):FlxColor
		return FlxColor.fromString('#' + value);

	function sfx(name:String, volume:Float = 1)
	{
		if (Paths.fileExists('sounds/' + name + '.ogg', AssetType.SOUND))
			FlxG.sound.play(Paths.sound(name), volume);
	}

	static var lastName:String = null;
	static var lastLength:Float = 0;

	function music(name:String, volume:Float = 0.8)
	{
		// Si ya está sonando esa canción, sigue sin reiniciarse
		var now = FlxG.sound.music;
		if (now != null && now.playing && name == lastName && Math.abs(now.length - lastLength) < 1) return;
		if (!Paths.fileExists('music/' + name + '.ogg', AssetType.SOUND)) return;
		FlxG.sound.playMusic(Paths.music(name), 0);
		FlxG.sound.music.fadeIn(1, 0, volume);
		lastName = name;
		lastLength = FlxG.sound.music.length;
	}

	// Volumen real del audio que está sonando, con un retraso en segundos
	function level(delay:Float = 0):Float
		return levelOf(FlxG.sound.music, delay);

	public static function levelOf(m:flixel.sound.FlxSound, delay:Float = 0):Float
	{
		if (m == null || !m.playing) return 0;
		var sum:Float = 0;
		try
		{
			@:privateAccess
			{
				var buffer = m._sound.__buffer;
				if (buffer == null || buffer.data == null) return 0;
				var bytes = Std.int(buffer.bitsPerSample / 8);
				var frame = buffer.channels * bytes;
				var now = Std.int((m.time / 1000 - delay) * buffer.sampleRate);
				var step = Std.int(buffer.sampleRate * 0.03 / 16);
				for (j in 0...16)
				{
					var pos = (now + j * step) * frame + bytes - 1;
					if (pos < 0 || pos >= buffer.data.length) continue;
					var v:Int = buffer.data[pos];
					if (v > 127) v -= 256;
					sum += v * v;
				}
			}
		}
		catch (e:Dynamic) return 0;
		return Math.sqrt(sum / 16) / 128;
	}

	function beat(elapsed:Float)
	{
		clock += elapsed;
		var target = Math.min(1, level() * 2);
		hit += (target - hit) * Math.min(1, elapsed * (target > hit ? 30 : 8));
	}

	// La nube se abre al entrar en una pantalla
	function openCloud()
	{
		if (cloudPath == null) return;
		var cloud = pic(cloudPath, 640 - cloudX, 360 - cloudY);
		cloud.origin.set(cloudX, cloudY);
		cloud.scale.set(9, 13);
		var cover = new FlxSprite(-300, -40).makeGraphic(1880, 800, FlxColor.WHITE);
		cover.color = hex(cloudColor);
		add(cover);
		FlxTween.tween(cover, {alpha: 0}, 0.35);
		FlxTween.tween(cloud.scale, {x: 0, y: 0}, 0.7, {ease: FlxEase.quadOut});
		cloudPath = null;
	}

	// La nube crece hasta tapar todo y después cambia de pantalla
	function closeCloud(done:Void->Void)
	{
		var cloud = pic(cloudPath, 640 - cloudX, 360 - cloudY);
		cloud.origin.set(cloudX, cloudY);
		cloud.scale.set(0, 0);
		var cover = new FlxSprite(-300, -40).makeGraphic(1880, 800, FlxColor.WHITE);
		cover.color = hex(cloudColor);
		cover.alpha = 0;
		add(cover);
		FlxTween.tween(cloud.scale, {x: 9, y: 13}, 0.7, {ease: FlxEase.quadIn});
		FlxTween.tween(cover, {alpha: 1}, 0.3, {startDelay: 0.4, onComplete: function(_) done()});
	}
}
