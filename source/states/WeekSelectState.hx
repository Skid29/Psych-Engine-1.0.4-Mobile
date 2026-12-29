package states;

import backend.WeekData;
import backend.Highscore;
import backend.Song;
import backend.Difficulty;
import objects.HealthIcon;
import flixel.FlxSprite;
import flixel.text.FlxText;

class WeekSelectState extends RecoveredBase
{
	static var week:Int = 0;
	public static var useOriginal:Bool = false; // abrir el Freeplay del motor

	final names = ['Week One', 'Week Two'];
	final songs = ['childs-play', 'suffering-siblings'];
	final titles = ['Childs Play', 'Suffering Siblings'];
	final icons = ['crack', 'max'];
	final fonts = ['Loading.ttf', 'dash.ttf'];
	final colors = ['AF66CE', '6BAA3C'];

	// 0 = lista, 1 = week 1, 2 = week 2
	final skies = ['semanas/cielotarde', 'week1/cielonoche', 'week2/cielooscuro'];
	final grasses = ['semanas/cespedtarde', 'week1/cespednoche', 'week2/cespedoscuro'];
	final cloudSets = ['semanas/nubetarde', 'week1/nubenoche', 'week2/nubeoscuro'];
	// nombre, borde izquierdo, borde derecho, velocidad
	final cloudInfo:Array<Array<Array<Dynamic>>> = [
		[['tres', 61, 429, 16], ['uno', 405, 837, 26], ['cuatro', 464, 693, 11], ['dos', 448, 1088, 20]],
		[['cuatro', 48, 524, 18], ['uno', 429, 805, 27], ['tres', 512, 775, 10], ['dos', 667, 1124, 22]],
		[['cuatro', 3, 597, 15], ['uno', 454, 997, 25], ['tres', 519, 1053, 9], ['dos', 505, 1191, 19]]
	];

	var sky:FlxSprite;
	var oldSky:FlxSprite;
	var grass:FlxSprite;
	var oldGrass:FlxSprite;
	var clouds:Array<FlxSprite> = [];
	var bars:Array<FlxSprite> = [];
	var drops:Array<FlxSprite> = [];
	var current:Int = 0;
	var boost:Float = 0;
	var boostDir:Int = 0;

	var title:FlxText;
	var items:Array<FlxSprite> = []; // todo lo que se borra al cambiar de vista
	var card:FlxSprite;
	var disc:FlxSprite;
	var label:FlxSprite;
	var portrait:FlxSprite;
	var portraitSize:Float = 1;
	var songText:FlxText;
	var typed:Float = 0;

	var inWeek:Bool = false;
	var leftArrow:FlxSprite;
	var rightArrow:FlxSprite;
	var busy:Bool = false;
	var spinning:Bool = false;
	var flashIn:Float = 3;
	var rainSound:FlxSound;

	override function create()
	{
		super.create();
		WeekData.reloadWeekFiles(false);
		Mods.loadTopMod();
		Difficulty.list = ['Normal'];

		sky = pic(null);
		oldSky = pic(null);
		for (i in 0...8)
		{
			var cloud = pic(null);
			cloud.alpha = i > 3 ? 0.8 : 1;
			clouds.push(cloud);
		}
		for (i in 0...24)
		{
			var bar = pic('fpui/bar', 11 + i * 53, 540);
			bar.alpha = 0.35;
			bars.push(bar);
		}
		grass = pic(null);
		oldGrass = pic(null);
		for (i in 0...40)
		{
			var drop = new FlxSprite(FlxG.random.int(0, 1400), FlxG.random.int(-30, 720));
			drop.makeGraphic(2, FlxG.random.int(16, 30), 0xFFBFD4FF);
			drop.angle = 10;
			drop.alpha = 0.45;
			add(drop);
			drops.push(drop);
		}
		title = txt('', 0, 28, 1280, 72);

		for (s in [sky, oldSky, grass, oldGrass]) s.scale.x = ScreenFit.wide();
		setBackground(0);
		showList(0);
		music('ambiente');


		// Flechas y botón de salir en vez de los controles de abajo
		leftArrow = CharacterSheet.arrow(180, 250, 100, 130, true);
		add(leftArrow);
		rightArrow = CharacterSheet.arrow(1000, 250, 100, 130, false);
		add(rightArrow);
		pic('MENU/salir');
		openCloud();
	}

	function setBackground(index:Int)
	{
		if (sky.graphic != null)
		{
			oldSky.loadGraphic(Paths.image('FONDO/cielo/' + skies[current]));
			oldGrass.loadGraphic(Paths.image('FONDO/cesped/' + grasses[current]));
		}
		current = index;
		sky.loadGraphic(Paths.image('FONDO/cielo/' + skies[index]));
		grass.loadGraphic(Paths.image('FONDO/cesped/' + grasses[index]));
		for (old in [oldSky, oldGrass])
		{
			FlxTween.cancelTweensOf(old);
			old.visible = old.graphic != null; // la primera vez no hay fondo anterior
			old.alpha = 1;
			FlxTween.tween(old, {alpha: 0}, 0.7, {ease: FlxEase.quadInOut});
		}
		for (i in 0...8)
		{
			var data = cloudInfo[index][i % 4];
			var left:Float = data[1];
			var right:Float = data[2];
			clouds[i].loadGraphic(Paths.image('FONDO/nubes/' + cloudSets[index] + data[0]));
			clouds[i].x = 0;
			if (i > 3)
			{
				clouds[i].x = (1280 + right - left) / 2;
				if (left + clouds[i].x > 1280) clouds[i].x -= 1280 + right - left;
			}
		}
		for (drop in drops) drop.visible = index == 2;
		if (rainSound != null)
		{
			rainSound.stop();
			rainSound = null;
		}
		if (index == 2 && Paths.fileExists('sounds/lluvia.ogg', openfl.utils.AssetType.SOUND))
			rainSound = FlxG.sound.play(Paths.sound('lluvia'), 0.35, true);
		for (bar in bars) bar.visible = index != 0;
	}

	function keep<T:FlxSprite>(s:T):T
	{
		items.push(s);
		return s;
	}

	function clearItems()
	{
		for (s in items)
		{
			FlxTween.cancelTweensOf(s);
			FlxTween.cancelTweensOf(s.scale);
			remove(s, true);
			s.destroy();
		}
		items = [];
		card = disc = label = portrait = null;
		songText = null;
		spinning = false;
	}

	// Cae desde arriba o sube desde abajo con rebote
	function slide(s:FlxSprite, from:Float, delay:Float)
	{
		var y = s.y;
		s.y = y + from;
		FlxTween.tween(s, {y: y}, 0.45, {startDelay: delay, ease: FlxEase.backOut});
	}

	function showList(step:Int)
	{
		clearItems();
		title.font = Paths.font('Loading.ttf');
		title.text = '- FREEPLAY -';
		var panel = keep(GardenUI.box(320, 478, 640, 100, 0xEE2E1245));
		add(panel);
		var line = keep(GardenUI.box(638, 492, 4, 72, FlxColor.WHITE, 0));
		add(line);

		var ring = keep(pic('fpui/card_ring'));
		ring.setGraphicSize(660, 340);
		ring.updateHitbox();
		ring.setPosition(310, 140);
		card = keep(pic('categoryLol'));
		card.setGraphicSize(640, 320);
		card.updateHitbox();
		card.setPosition(320, 150);
		for (s in [ring, card])
		{
			if (step == 0) slide(s, -600, 0.1);
			else
			{
				var x = s.x;
				s.x = x + step * 720;
				s.angle = step * 10;
				FlxTween.tween(s, {x: x, angle: 0}, 0.45, {ease: FlxEase.backOut});
			}
		}

		// El nombre salta letra por letra
		var name = names[week];
		var start = 640 - name.length * 26;
		for (i in 0...name.length)
		{
			var letter = keep(txt(name.charAt(i), start + i * 52 - 4, 390, 60, 60));
			letter.alpha = 0;
			letter.y += 30;
			FlxTween.tween(letter, {alpha: 1, y: 390}, 0.25, {startDelay: 0.1 + i * 0.04, ease: FlxEase.backOut});
		}

		var score = Highscore.getScore(songs[week], 0);
		var rating = Highscore.getRating(songs[week], 0);
		var grade = score <= 0 ? '-' : rating >= 0.95 ? 'S' : rating >= 0.9 ? 'A' : rating >= 0.8 ? 'B' : rating >= 0.7 ? 'C' : rating >= 0.6 ? 'D' : 'F';
		var badge = keep(pic('fpui/circle', 903, 113));
		badge.color = hex('222222');
		var letterGrade = keep(txt(grade, 897, 130, 116, 64, grade == '-' ? 'numeros.ttf' : 'Loading.ttf'));
		for (s in [badge, cast(letterGrade, FlxSprite)])
		{
			s.scale.set(2.5, 2.5);
			s.alpha = 0;
			FlxTween.tween(s, {alpha: 1}, 0.2, {startDelay: 0.45});
			FlxTween.tween(s.scale, {x: 1, y: 1}, 0.2, {startDelay: 0.45});
		}
		keep(txt('PUNTOS', 290, 484, 300, 30));
		keep(txt('PRECISION', 690, 484, 300, 30));
		var pts = keep(txt('0', 290, 522, 300, 40, 'numeros.ttf'));
		var acc = keep(txt('0%', 690, 522, 300, 40, 'numeros.ttf'));
		FlxTween.num(0, 1, 0.6, null, function(p:Float)
		{
			if (!pts.exists) return;
			pts.text = Std.string(Math.floor(score * p));
			acc.text = Math.floor(rating * p * 100) + '%';
		});
	}

	function showWeek()
	{
		clearItems();
		title.font = Paths.font(fonts[week]);
		title.text = names[week];
		title.y = -130;
		FlxTween.tween(title, {y: 28}, 0.35, {ease: FlxEase.backOut});

		var pill = keep(pic('fpui/pill', 200, 292));
		pill.color = FlxColor.BLACK;
		pill.alpha = 0.65;
		var x = pill.x;
		pill.x -= 900;
		FlxTween.tween(pill, {x: x}, 0.4, {startDelay: 0.15, ease: FlxEase.backOut});

		songText = keep(txt(' ', 200, 303, 650, titles[week].length > 12 ? 38 : 56, fonts[week]));
		songText.color = hex('FFE44D');
		typed = -0.4;

		var small = new HealthIcon(icons[week]);
		small.setPosition(40, 259);
		add(keep(small));
		small.scale.set(0, 0);
		FlxTween.tween(small.scale, {x: 1, y: 1}, 0.35, {startDelay: 0.5, ease: FlxEase.backOut});

		disc = keep(pic('fpui/disc', 900, 200));
		label = keep(pic('fpui/label', 980, 280));
		label.color = hex(colors[week]);
		var frame = keep(pic('fpui/frame', 890, 190));
		frame.color = hex(colors[week]);
		var face = new HealthIcon(icons[week]);
		add(keep(face));
		face.setGraphicSize(260, 260);
		face.updateHitbox();
		face.setPosition(900, 200);
		portrait = face;
		portraitSize = face.scale.x;
		var needle = keep(pic('fpui/needle', 1090, 40));
		needle.angle = -35;
		for (s in [disc, label, frame, portrait, needle]) slide(s, -650, 0.5);

		var scoreLabel = keep(txt('PUNTOS', 850, 480, 360, 28, fonts[week]));
		var score = keep(txt(Std.string(Highscore.getScore(songs[week], 0)), 850, 516, 360, 36, 'numeros.ttf'));
		var diff = keep(txt('NORMAL', 870, 143, 320, 36, fonts[week]));
		for (s in [scoreLabel, score, diff])
		{
			s.alpha = 0;
			FlxTween.tween(s, {alpha: 1}, 0.3, {startDelay: 0.85});
		}

		// Sale el disco y baja la aguja
		var mine = disc;
		new FlxTimer().start(1.1, function(_)
		{
			if (disc != mine || busy) return;
			spinning = true;
			FlxTween.tween(disc, {x: 1020}, 0.5, {ease: FlxEase.backOut});
			FlxTween.tween(label, {x: 1100}, 0.5, {ease: FlxEase.backOut});
			FlxTween.tween(needle, {angle: 0}, 0.35, {startDelay: 0.4});
		});
		new FlxTimer().start(0.6, function(_)
		{
			if (disc == mine && !busy) music(icons[week], 0.7);
		});
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		beat(elapsed);
		boost = Math.max(0, boost - elapsed * 2);

		for (i in 0...8)
		{
			var data = cloudInfo[current][i % 4];
			var left:Float = data[1];
			var right:Float = data[2];
			var speed:Float = data[3];
			clouds[i].x += (speed + boostDir * boost * 900) * elapsed;
			if (left + clouds[i].x > 1280) clouds[i].x -= 1280 + right - left;
			else if (right + clouds[i].x < 0) clouds[i].x += 1280 + right - left;
			clouds[i].y = (i > 3 ? [45, -40, 50, -35][i - 4] : 0) - hit * 7;
		}
		grass.x = oldGrass.x = Math.sin(clock * (current == 2 ? 2.2 : 1.2)) * (current == 2 ? 11 : 6);
		title.scale.set(1 + hit * 0.07, 1 + hit * 0.07);

		if (current != 0)
		{
			for (i in 0...24)
			{
				var target = 540 - Math.min(200, level(Math.abs(i - 11.5) * 0.025) * 420);
				bars[i].y += (target - bars[i].y) * (target < bars[i].y ? 0.5 : 0.15);
			}
		}

		if (current == 2)
		{
			for (i in 0...40)
			{
				var drop = drops[i];
				var speed = 650 + (i % 5) * 70;
				drop.x -= speed * 0.18 * elapsed;
				drop.y += speed * elapsed;
				if (drop.y > 720) drop.setPosition(FlxG.random.int(0, 1400), FlxG.random.int(-120, -30));
			}
			flashIn -= elapsed;
			if (flashIn <= 0)
			{
				flashIn = FlxG.random.int(5, 10);
				FlxG.camera.flash(0x59B9B4FF, 0.6);
				new FlxTimer().start(0.5, function(_) sfx('trueno' + FlxG.random.int(1, 3), 0.8));
			}
		}

		if (songText != null)
		{
			typed += elapsed;
			var n = Std.int(Math.max(0, Math.min(1, typed / 0.35)) * titles[week].length);
			songText.text = n > 0 ? titles[week].substr(0, n) : ' ';
		}
		if (portrait != null) portrait.scale.set(portraitSize * (1 + hit * 0.09), portraitSize * (1 + hit * 0.09));
		if (spinning)
		{
			disc.angle += elapsed * (busy ? 720 : 120);
			label.angle = disc.angle;
		}

		leftArrow.visible = rightArrow.visible = !inWeek;
		if (busy) return;

		var mx = FlxG.mouse.x;
		var my = FlxG.mouse.y;
		var tap = FlxG.mouse.justPressed;
		var tapLeft = tap && !inWeek && mx > 160 && mx < 300 && my > 230 && my < 400;
		var tapRight = tap && !inWeek && mx > 980 && mx < 1120 && my > 230 && my < 400;
		var tapExit = tap && mx > 1100 && my > 550;
		// La imagen entra a la semana; el nombre de la canción la empieza
		var tapEnter = tap && (inWeek ? mx > 200 && mx < 850 && my > 280 && my < 400 : mx > 320 && mx < 960 && my > 150 && my < 470);

		if (!inWeek && (controls.UI_LEFT_P || controls.UI_RIGHT_P || tapLeft || tapRight))
		{
			var step = controls.UI_RIGHT_P || tapRight ? 1 : -1;
			var arrow = step > 0 ? rightArrow : leftArrow;
			arrow.scale.set(1.3, 1.3);
			FlxTween.tween(arrow.scale, {x: 1, y: 1}, 0.25, {ease: FlxEase.backOut});
			week = 1 - week;
			boost = 1;
			boostDir = -step;
			sfx('scrollMenu');
			showList(step);
		}

		if (controls.ACCEPT || tapEnter)
		{
			if (!inWeek)
			{
				sfx('confirmMenu');
				inWeek = true;
				setBackground(week + 1);
				showWeek();
			}
			else playSong();
		}
		else if (controls.BACK || tapExit)
		{
			sfx('cancelMenu');
			if (inWeek)
			{
				inWeek = false;
				setBackground(0);
				showList(0);
				music('ambiente');
			}
			else
			{
				busy = true;
				if (RecoveredBase.cloudPath == null) RecoveredBase.cloudPath = 'FONDO/nubes/semanas/nubetardeuno';
				closeCloud(function() MusicBeatState.switchState(new RecoveredMenuState()));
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
			title.text = 'ERROR: ' + e.message;
			return;
		}

		busy = true;
		sfx('entre');
		if (FlxG.sound.music != null) FlxG.sound.music.fadeOut(0.4, 0);
		FlxTween.tween(FlxG.camera, {zoom: 1.12}, 0.9, {ease: FlxEase.quadIn});
		flixel.effects.FlxFlicker.flicker(songText, 1.1, 0.08);
		FlxG.camera.fade(FlxColor.BLACK, 1.1, false, function()
		{
			LoadingState.prepareToSong();
			LoadingState.loadAndSwitchState(new PlayState());
			#if !SHOW_LOADING_SCREEN FlxG.sound.music.stop(); #end
		});
	}
}
