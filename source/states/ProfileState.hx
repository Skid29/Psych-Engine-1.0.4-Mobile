package states;

import flixel.FlxSprite;
import flixel.text.FlxText;
import backend.Highscore;

// Perfiles: elegir foto y ver tus estadísticas
class ProfileState extends RecoveredBase
{
	public static final NAMES:Array<String> = ['Crack', 'Max', 'Fire', 'Waty', 'Dashy', 'Derick'];

	var pictures:Array<FlxSprite> = [];
	var big:FlxSprite;
	var nameText:FlxText;
	var selected:Int = 0;
	var leaving:Bool = false;
	var back:FlxText;

	// Foto de un perfil ajustada a un cuadro
	public static function photo(name:String, x:Float, y:Float, size:Int):FlxSprite
	{
		var s = new FlxSprite(x, y);
		picture(s, name, size);
		s.antialiasing = ClientPrefs.data.antialiasing;
		return s;
	}

	static function picture(s:FlxSprite, name:String, size:Int)
	{
		if (Paths.fileExists('images/perfil/' + name + '.png', openfl.utils.AssetType.IMAGE)) s.loadGraphic(Paths.image('perfil/' + name));
		else s.makeGraphic(size, size, 0xFF333333); // todavía sin foto
		s.setGraphicSize(size, size);
		s.updateHitbox();
	}

	var sheet:CharacterSheet;
	var info:FlxSprite;

	override function create()
	{
		super.create();
		add(new GardenBackground());
		var panel = new FlxSprite(140, 100).makeGraphic(1000, 410, 0xAA000000);
		add(panel);
		txt('PERFIL', 0, 20, 1280, 64);
		selected = Std.int(Math.max(0, NAMES.indexOf(ClientPrefs.data.profile)));

		big = photo(NAMES[selected], 180, 130, 290);
		add(big);
		nameText = txt('', 170, 430, 310, 48);

		var stats = FlxG.save.data.profileStats;
		var value = function(key:String):Int
		{
			var n:Null<Int> = stats == null ? null : Reflect.field(stats, key);
			return n == null ? 0 : n;
		};
		var childs = SongBook.score('childs-play');
		var siblings = SongBook.score('suffering-siblings');
		var done = 0;
		var total = 0;
		for (week in SongBook.WEEKS)
			for (track in week.tracks)
			{
				total++;
				if (SongBook.passed(track.id)) done++;
			}
		var lines = [
			'Canciones completadas: $done / $total',
			'Partidas ganadas: ' + value('wins'),
			'Sicks totales: ' + value('sicks'),
			'Fallos totales: ' + value('misses'),
			'Combo maximo: ' + value('combo'),
			'Childs Play: $childs',
			'Suffering Siblings: $siblings'
		];
		for (i in 0...lines.length)
		{
			var t = txt(lines[i], 520, 125 + i * 52, 600, 30, 'vcr.ttf');
			var y = t.y;
			t.alpha = 0;
			t.y += 30;
			FlxTween.tween(t, {y: y, alpha: 1}, 0.35, {startDelay: 0.1 + i * 0.07, ease: FlxEase.backOut});
		}

		for (i in 0...NAMES.length)
		{
			var s = photo(NAMES[i], 265 + i * 135, 535, 110);
			add(s);
			pictures.push(s);
			s.y += 250;
			FlxTween.tween(s, {y: 535}, 0.45, {startDelay: i * 0.07, ease: FlxEase.backOut});
			txt(NAMES[i], 255 + i * 135, 665, 130, 24);
		}
		back = txt('< VOLVER', 10, 640, 220, 36);
		// Flecha que abre la ficha del personaje
		info = CharacterSheet.arrow(430, 115, 90, 80, false);
		info.angle = 90;
		add(info);
		choose(selected);
		music('ambiente');
		openCloud();
	}

	function choose(index:Int)
	{
		selected = index;
		ClientPrefs.data.profile = NAMES[index];
		picture(big, NAMES[index], 290);
		var size = big.scale.x;
		big.scale.set(size * 0.7, size * 0.7);
		FlxTween.cancelTweensOf(big.scale);
		FlxTween.tween(big.scale, {x: size, y: size}, 0.3, {ease: FlxEase.backOut});
		nameText.text = NAMES[index];
		for (i in 0...pictures.length) pictures[i].alpha = i == index ? 1 : 0.45;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		if (leaving) return;
		if (sheet != null)
		{
			if (sheet.closed || controls.BACK)
			{
				sfx('cancelMenu');
				remove(sheet, true);
				sheet.destroy();
				sheet = null;
			}
			return;
		}
		if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(info))
		{
			sfx('confirmMenu');
			sheet = new CharacterSheet(NAMES[selected]);
			add(sheet);
			sheet.y = 720;
			FlxTween.tween(sheet, {y: 0}, 0.35, {ease: FlxEase.backOut});
			return;
		}
		if (controls.UI_LEFT_P || controls.UI_RIGHT_P)
		{
			sfx('scrollMenu');
			choose(FlxMath.wrap(selected + (controls.UI_LEFT_P ? -1 : 1), 0, NAMES.length - 1));
		}
		if (FlxG.mouse.justPressed)
		{
			for (i in 0...pictures.length)
				if (FlxG.mouse.overlaps(pictures[i]))
				{
					sfx('confirmMenu');
					choose(i);
				}
		}
		if (controls.BACK || (FlxG.mouse.justPressed && FlxG.mouse.overlaps(back)))
		{
			leaving = true;
			sfx('cancelMenu');
			ClientPrefs.saveSettings();
			MusicBeatState.switchState(new RecoveredMenuState());
		}
	}
}
