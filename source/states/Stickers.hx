package states;

import openfl.display.Sprite;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.events.Event;
import openfl.utils.AssetType;
import flixel.FlxG;

// Stickers por encima de todo el juego: siguen ahí al cambiar de pantalla
class Stickers extends Sprite
{
	public static var busy:Bool = false;

	static inline var IN_TIME:Float = 0.8;
	static inline var OUT_TIME:Float = 0.6;

	var list:Array<Sprite> = [];
	var clock:Float = 0;
	var last:Int = 0;
	var lastSound:Float = 0;
	var shown:Int = 0;
	var phase:Int = 0; // 0 tapa, 1 espera, 2 destapa
	var done:Void->Void;

	public static function toFreeplay()
	{
		if (busy) return;
		busy = true;
		FlxG.stage.addChild(new Stickers(function()
		{
			Mods.loadTopMod();
			FlxTransitionableState.skipNextTransIn = true;
			FlxTransitionableState.skipNextTransOut = true;
			// Si la canción se abrió en Freeplay Classic, se vuelve allí
			if (WeekSelectState.classic)
			{
				WeekSelectState.useOriginal = true;
				MusicBeatState.switchState(new FreeplayState());
			}
			else MusicBeatState.switchState(new WeekSelectState());
		}));
	}

	public function new(done:Void->Void)
	{
		super();
		this.done = done;
		var names = ['crack', 'dashy', 'fire', 'max', 'wate'];
		var images:Map<String, BitmapData> = new Map();
		var spots:Array<Array<Float>> = [];
		for (row in 0...7)
			for (col in -2...11)
				spots.push([col * 160 + FlxG.random.int(-25, 25), row * 120 + FlxG.random.int(-20, 20)]);
		FlxG.random.shuffle(spots);
		spots.push([640, 360]);

		for (spot in spots)
		{
			var key = names[FlxG.random.int(0, 4)] + FlxG.random.int(1, 3);
			if (!images.exists(key))
			{
				var path = Paths.modFolders('images/STICKERS/' + key + '.png');
				images.set(key, FileSystem.exists(path) ? BitmapData.fromFile(path) : new BitmapData(300, 300, false, 0xFF222222));
			}
			var picture = new Bitmap(images.get(key));
			picture.smoothing = true;
			picture.x = -picture.width / 2;
			picture.y = -picture.height / 2;
			var sticker = new Sprite();
			sticker.addChild(picture);
			sticker.x = spot[0];
			sticker.y = spot[1];
			sticker.rotation = FlxG.random.int(-30, 30);
			sticker.scaleX = sticker.scaleY = FlxG.random.float(1, 1.18);
			sticker.visible = false;
			addChild(sticker);
			list.push(sticker);
		}
		last = openfl.Lib.getTimer();
		addEventListener(Event.ENTER_FRAME, step);
	}

	function click()
	{
		if (clock - lastSound < 0.06) return;
		lastSound = clock;
		var key = 'STICKERS/keyClick' + FlxG.random.int(1, 9);
		if (Paths.fileExists('sounds/' + key + '.ogg', AssetType.SOUND))
			FlxG.sound.play(Paths.sound(key), 0.5);
	}

	function step(_)
	{
		var now = openfl.Lib.getTimer();
		clock += Math.min(0.05, (now - last) / 1000);
		last = now;
		// Siempre por delante del juego, alineados con su pantalla
		x = FlxG.game.x;
		y = FlxG.game.y;
		scaleX = FlxG.scaleMode.scale.x;
		scaleY = FlxG.scaleMode.scale.y;

		if (phase == 0)
		{
			var target = Std.int(Math.min(list.length, clock / IN_TIME * list.length));
			while (shown < target)
			{
				list[shown++].visible = true;
				click();
			}
			if (clock >= IN_TIME + 0.15)
			{
				phase = 1;
				clock = lastSound = 0;
				done();
			}
		}
		else if (phase == 1)
		{
			if (clock >= 0.4)
			{
				phase = 2;
				clock = lastSound = 0;
				shown = 0;
			}
		}
		else
		{
			var target = Std.int(Math.min(list.length, clock / OUT_TIME * list.length));
			while (shown < target)
			{
				list[shown++].visible = false;
				click();
			}
			if (shown >= list.length)
			{
				removeEventListener(Event.ENTER_FRAME, step);
				if (parent != null) parent.removeChild(this);
				busy = false;
			}
		}
	}
}
