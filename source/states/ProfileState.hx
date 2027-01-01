package states;

import flixel.FlxSprite;
import flixel.text.FlxText;
import backend.Highscore;

// Perfiles: elegir foto y ver tus estadísticas
class ProfileState extends RecoveredBase
{
	public static final NAMES:Array<String> = ['Crack', 'Max', 'Fire', 'fireveryhot', 'Waty', 'Dashy', 'Derick'];

	static final TITLES:Array<String> = ['Crack', 'Max', 'Fire', 'Very Hot', 'Waty', 'Dashy', 'Derick'];
	static final COLORS:Array<Int> = [0xFF8E44AD, 0xFFD04A8C, 0xFF8FB320, 0xFFE8641E, 0xFF2FA7C9, 0xFF1F7FC4, 0xFF4B3A7A];

	var cards:Array<Array<FlxSprite>> = [];
	var frame:FlxSprite;
	var big:FlxSprite;
	var nameText:FlxText;
	var story:FlxSprite;
	var back:FlxSprite;
	var sheet:CharacterSheet;
	var selected:Int = 0;
	var leaving:Bool = false;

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

	// Agrega la pieza y la hace entrar desde abajo
	function piece<T:FlxSprite>(s:T, delay:Float):T
	{
		add(s);
		var y = s.y;
		s.y = y + 500;
		FlxTween.tween(s, {y: y}, 0.45, {startDelay: delay, ease: FlxEase.backOut});
		return s;
	}

	override function create()
	{
		super.create();
		add(new GardenBackground());
		selected = Std.int(Math.max(0, NAMES.indexOf(ClientPrefs.data.profile)));
		piece(GardenUI.box(380, 8, 520, 76, 0xFF3B1F66, 70), 0);
		piece(txt('PERFIL', 380, 18, 520, 52), 0);

		// Retrato circular del personaje
		piece(GardenUI.box(100, 82, 360, 360, 0xFFFFD54A, 360), 0.05);
		frame = piece(GardenUI.box(110, 92, 340, 340, FlxColor.WHITE, 340), 0.05);
		piece(GardenUI.box(132, 114, 296, 296, 0x44FFFFFF, 296), 0.1);
		big = piece(photo(NAMES[selected], 160, 140, 240), 0.1);
		nameText = piece(txt('', 60, 440, 440, 40), 0.15);
		story = piece(GardenUI.box(140, 496, 280, 44, 0xFF2E1245, 44), 0.15);
		piece(txt('VER HISTORIA', 140, 503, 280, 26, 'vcr.ttf'), 0.15);

		var stats = FlxG.save.data.profileStats;
		var value = function(key:String):Int
		{
			var n:Null<Int> = stats == null ? null : Reflect.field(stats, key);
			return n == null ? 0 : n;
		};
		var done = 0;
		var total = 0;
		for (week in SongBook.WEEKS)
			for (track in week.tracks)
			{
				total++;
				if (SongBook.passed(track.id)) done++;
			}
		var rows = [
			['Canciones completadas', '$done / $total'],
			['Partidas ganadas', '' + value('wins')],
			['Sicks totales', '' + value('sicks')],
			['Fallos totales', '' + value('misses')],
			['Combo maximo', '' + value('combo')],
			['Childs Play', '' + SongBook.score('childs-play')],
			['Suffering Siblings', '' + SongBook.score('suffering-siblings')]
		];
		for (i in 0...rows.length)
		{
			var y = 96 + i * 60;
			var delay = 0.1 + i * 0.04;
			piece(GardenUI.box(540, y, 680, 52, i % 2 == 0 ? 0xDD2E1245 : 0xDD3B1F66, 40), delay);
			var label = piece(txt(rows[i][0], 565, y + 10, 420, 28, 'vcr.ttf'), delay);
			label.alignment = LEFT;
			var number = piece(txt(rows[i][1], 990, y + 10, 205, 28, 'vcr.ttf'), delay);
			number.alignment = RIGHT;
			number.color = 0xFFFFE44D;
		}

		for (i in 0...NAMES.length)
		{
			var x = 196 + i * 146;
			var delay = 0.2 + i * 0.05;
			var card = piece(GardenUI.box(x, 566, 120, 120, FlxColor.WHITE, 120), delay);
			card.color = COLORS[i];
			var face = piece(photo(NAMES[i], x + 12, 578, 96), delay);
			var name = piece(txt(TITLES[i], x - 10, 692, 140, 20, 'vcr.ttf'), delay);
			cards.push([card, face, name]);
		}
		back = piece(GardenUI.box(16, 612, 160, 76, 0xFFD64550, 50), 0.2);
		piece(txt('VOLVER', 16, 632, 160, 30, 'vcr.ttf'), 0.2);

		choose(selected);
		music('ambiente');
		openCloud();
	}

	function choose(index:Int)
	{
		selected = index;
		ClientPrefs.data.profile = NAMES[index];
		frame.color = COLORS[index];
		picture(big, NAMES[index], 240);
		var size = big.scale.x;
		big.scale.set(size * 0.6, size * 0.6);
		FlxTween.cancelTweensOf(big.scale);
		FlxTween.tween(big.scale, {x: size, y: size}, 0.35, {ease: FlxEase.backOut});
		nameText.text = TITLES[index];
		// La tarjeta elegida se levanta
		for (i in 0...cards.length)
		{
			var on = i == index;
			for (part in 0...3)
			{
				var s = cards[i][part];
				var y = [566, 578, 692][part] - (on ? 16 : 0);
				FlxTween.cancelTweensOf(s);
				FlxTween.tween(s, {y: y, alpha: on ? 1 : 0.55}, 0.25, {ease: FlxEase.backOut});
			}
		}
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
		if (controls.UI_LEFT_P || controls.UI_RIGHT_P)
		{
			sfx('scrollMenu');
			choose(FlxMath.wrap(selected + (controls.UI_LEFT_P ? -1 : 1), 0, NAMES.length - 1));
		}

		var tap = FlxG.mouse.justPressed;
		if (tap)
			for (i in 0...cards.length)
				if (FlxG.mouse.overlaps(cards[i][0]))
				{
					sfx('confirmMenu');
					GardenUI.leaves(this, FlxG.mouse.x, FlxG.mouse.y);
					choose(i);
					return;
				}
		if (tap && FlxG.mouse.overlaps(story))
		{
			sfx('confirmMenu');
			sheet = new CharacterSheet(NAMES[selected] == 'fireveryhot' ? 'VeryHot' : NAMES[selected]);
			add(sheet);
			sheet.y = 720;
			FlxTween.tween(sheet, {y: 0}, 0.35, {ease: FlxEase.backOut});
		}
		else if (controls.BACK || (tap && FlxG.mouse.overlaps(back)))
		{
			leaving = true;
			sfx('cancelMenu');
			ClientPrefs.saveSettings();
			MusicBeatState.switchState(new RecoveredMenuState());
		}
	}
}
