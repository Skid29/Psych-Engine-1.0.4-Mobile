package states;

import backend.WeekData;
import backend.Highscore;
import backend.Song;
import backend.Difficulty;
import objects.HealthIcon;

// Freeplay propio de 2 semanas (parte 1: fondos, tarjetas y canciones)
class WeekSelectState extends MusicBeatState
{
	static var week:Int = 0;

	final names = ['Week One', 'Week Two'];
	final songs = ['childs-play', 'suffering-siblings'];
	final titles = ['Childs Play', 'Suffering Siblings'];
	final icons = ['crack', 'max'];

	// 0 = lista, 1 = week 1, 2 = week 2
	final skies = ['semanas/cielotarde', 'week1/cielonoche', 'week2/cielooscuro'];
	final grasses = ['semanas/cespedtarde', 'week1/cespednoche', 'week2/cespedoscuro'];
	final cloudSets = ['semanas/nubetarde', 'week1/nubenoche', 'week2/nubeoscuro'];
	// nombre, borde izquierdo, borde derecho, velocidad
	final cloudData:Array<Array<Array<Dynamic>>> = [
		[['tres', 61, 429, 16], ['uno', 405, 837, 26], ['cuatro', 464, 693, 11], ['dos', 448, 1088, 20]],
		[['cuatro', 48, 524, 18], ['uno', 429, 805, 27], ['tres', 512, 775, 10], ['dos', 667, 1124, 22]],
		[['cuatro', 3, 597, 15], ['uno', 454, 997, 25], ['tres', 519, 1053, 9], ['dos', 505, 1191, 19]]
	];

	var sky:FlxSprite;
	var grass:FlxSprite;
	var clouds:Array<FlxSprite> = [];
	var current:Int = 0;

	var card:FlxSprite;
	var icon:HealthIcon;
	var title:FlxText;
	var label:FlxText;
	var scoreText:FlxText;
	var inWeek:Bool = false;
	var leaving:Bool = false;

	override function create()
	{
		persistentUpdate = true;
		PlayState.isStoryMode = false;
		WeekData.reloadWeekFiles(false);
		Mods.loadTopMod();
		Difficulty.list = ['Normal'];

		sky = new FlxSprite();
		add(sky);
		for (i in 0...8)
		{
			var cloud = new FlxSprite();
			cloud.alpha = i > 3 ? 0.8 : 1;
			clouds.push(cloud);
			add(cloud);
		}
		grass = new FlxSprite();
		add(grass);

		card = new FlxSprite().loadGraphic(Paths.image('categoryLol'));
		card.setGraphicSize(0, 320);
		card.updateHitbox();
		card.screenCenter();
		add(card);

		title = makeText(30, 64);
		label = makeText(510, 52);
		scoreText = makeText(580, 30);

		setBackground(0);
		refresh();

		#if mobile
		addVirtualPad('LEFT_RIGHT', 'A_B');
		#end
		super.create();
	}

	function makeText(y:Float, size:Int):FlxText
	{
		var text = new FlxText(0, y, FlxG.width, '', size);
		text.setFormat(Paths.font('vcr.ttf'), size, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		text.borderSize = 3;
		add(text);
		return text;
	}

	function setBackground(index:Int)
	{
		current = index;
		sky.loadGraphic(Paths.image('FONDO/cielo/' + skies[index]));
		grass.loadGraphic(Paths.image('FONDO/cesped/' + grasses[index]));
		for (i in 0...8)
		{
			var data = cloudData[index][i % 4];
			var left:Float = data[1];
			var right:Float = data[2];
			clouds[i].loadGraphic(Paths.image('FONDO/nubes/' + cloudSets[index] + data[0]));
			clouds[i].x = 0;
			if (i > 3)
			{
				clouds[i].x = (1280 + right - left) / 2;
				if (left + clouds[i].x > 1280) clouds[i].x -= 1280 + right - left;
			}
			clouds[i].y = i > 3 ? [45, -40, 50, -35][i - 4] : 0;
		}
	}

	function refresh()
	{
		card.visible = !inWeek;
		title.text = inWeek ? names[week] : 'FREEPLAY';
		label.text = inWeek ? titles[week] : '< ' + names[week] + ' >';
		scoreText.text = 'PUNTOS: ' + Highscore.getScore(songs[week], 0);

		if (icon != null)
		{
			remove(icon);
			icon.destroy();
			icon = null;
		}
		if (inWeek)
		{
			icon = new HealthIcon(icons[week]);
			icon.setGraphicSize(260, 260);
			icon.updateHitbox();
			icon.screenCenter();
			add(icon);
		}
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		for (i in 0...8)
		{
			var data = cloudData[current][i % 4];
			var left:Float = data[1];
			var right:Float = data[2];
			var speed:Float = data[3];
			clouds[i].x += speed * elapsed;
			if (left + clouds[i].x > 1280) clouds[i].x -= 1280 + right - left;
		}

		if (leaving) return;

		if (!inWeek && (controls.UI_LEFT_P || controls.UI_RIGHT_P))
		{
			week = 1 - week;
			FlxG.sound.play(Paths.sound('scrollMenu'));
			refresh();
		}

		if (controls.ACCEPT)
		{
			FlxG.sound.play(Paths.sound('confirmMenu'));
			if (!inWeek)
			{
				inWeek = true;
				setBackground(week + 1);
				refresh();
			}
			else playSong();
		}
		else if (controls.BACK)
		{
			FlxG.sound.play(Paths.sound('cancelMenu'));
			if (inWeek)
			{
				inWeek = false;
				setBackground(0);
				refresh();
			}
			else
			{
				leaving = true;
				MusicBeatState.switchState(new MainMenuState());
			}
		}
	}

	function playSong()
	{
		var song = songs[week];
		PlayState.storyWeek = 0;
		for (i in 0...WeekData.weeksList.length)
		{
			var data = WeekData.weeksLoaded.get(WeekData.weeksList[i]);
			for (entry in data.songs)
			{
				if (Paths.formatToSongPath(entry[0]) == song)
				{
					PlayState.storyWeek = i;
					WeekData.setDirectoryFromWeek(data);
				}
			}
		}

		try
		{
			Difficulty.list = ['Normal'];
			Song.loadFromJson(Highscore.formatSong(song, 0), song);
			PlayState.storyDifficulty = 0;
		}
		catch (e:haxe.Exception)
		{
			scoreText.text = 'ERROR: ' + e.message;
			return;
		}

		leaving = true;
		LoadingState.prepareToSong();
		LoadingState.loadAndSwitchState(new PlayState());
		#if !SHOW_LOADING_SCREEN FlxG.sound.music.stop(); #end
	}
}
