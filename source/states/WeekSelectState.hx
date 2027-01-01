package states;

import backend.WeekData;
import backend.Highscore;
import backend.Song;
import backend.Difficulty;
import flixel.FlxSprite;
import flixel.text.FlxText;
import states.SongBook.Track;

class WeekSelectState extends RecoveredBase
{
	static var week:Int = 0;
	static var choice:Int = 0;
	public static var useOriginal:Bool = false; // abrir el Freeplay del motor
	public static var classic:Bool = false; // la canción se abrió desde Freeplay Classic

	// 0 = atardecer, 1 = noche, 2 = lluvia
	final skies = ['semanas/cielotarde', 'week1/cielonoche', 'week2/cielooscuro'];
	final grasses = ['semanas/cespedtarde', 'week1/cespednoche', 'week2/cespedoscuro'];
	final cloudSets = ['semanas/nubetarde', 'week1/nubenoche', 'week2/nubeoscuro'];
	// nombre, borde izquierdo, borde derecho, velocidad
	final cloudInfo:Array<Array<Array<Dynamic>>> = [
		[['tres', 61, 429, 16], ['uno', 405, 837, 26], ['cuatro', 464, 693, 11], ['dos', 448, 1088, 20]],
		[['cuatro', 48, 524, 18], ['uno', 429, 805, 27], ['tres', 512, 775, 10], ['dos', 667, 1124, 22]],
		[['cuatro', 3, 597, 15], ['uno', 454, 997, 25], ['tres', 519, 1053, 9], ['dos', 505, 1191, 19]]
	];

	var shaderSky:ShaderSky;
	var sky:FlxSprite;
	var oldSky:FlxSprite;
	var grass:FlxSprite;
	var oldGrass:FlxSprite;
	var clouds:Array<FlxSprite> = [];
	var bars:Array<FlxSprite> = [];
	var drops:Array<FlxSprite> = [];
	var splashes:Array<FlxSprite> = [];
	var mist:FlxSprite;
	var current:Int = -1;
	var boost:Float = 0;
	var boostDir:Int = 0;
	var flashIn:Float = 3;
	var rainSound:FlxSound;

	var title:FlxText;
	var leftArrow:FlxSprite;
	var rightArrow:FlxSprite;
	var items:Array<FlxSprite> = [];
	var pills:Array<FlxSprite> = [];
	var disc:FlxSprite;
	var label:FlxSprite;
	var portrait:FlxSprite;
	var portraitSize:Float = 1;
	var songText:FlxText;

	var inWeek:Bool = false;
	var busy:Bool = false;
	var glitch:Float = 0;
	var reveal:Float = -1;
	var startX:Float = -1;

	override function create()
	{
		super.create();
		classic = false;
		WeekData.reloadWeekFiles(false);
		Mods.loadTopMod();

		sky = pic(null);
		oldSky = pic(null);
		for (i in 0...8)
		{
			var cloud = pic(null);
			cloud.alpha = i > 3 ? 0.8 : 1;
			clouds.push(cloud);
		}
		if (ShaderSky.enabled())
		{
			shaderSky = new ShaderSky(themeFor(0));
			add(shaderSky);
			sky.visible = oldSky.visible = false;
			for (cloud in clouds) cloud.visible = false;
		}
		for (i in 0...24)
		{
			var bar = pic('fpui/bar', 11 + i * 53, 540);
			bar.alpha = 0.35;
			bars.push(bar);
		}
		grass = pic(null);
		oldGrass = pic(null);
		for (s in [sky, oldSky, grass, oldGrass]) s.scale.x = ScreenFit.wide();
		if (shaderSky != null)
		{
			grass.loadGraphic(Paths.image('MENUORIGINS/cesped'));
			grass.scale.x = 1.02 * ScreenFit.wide();
			oldGrass.visible = false;
		}
		mist = new FlxSprite(-300, 470).makeGraphic(1880, 250, 0xFFB9C6E8);
		mist.alpha = 0.16;
		add(mist);
		for (i in 0...100)
		{
			var depth = i % 3; // 0 lejos, 2 cerca
			var drop = new FlxSprite(FlxG.random.int(-250, 1620), FlxG.random.int(-60, 720));
			drop.makeGraphic(1 + depth, 14 + depth * 14, 0xFFD6E4FF);
			drop.angle = 11;
			drop.alpha = 0.25 + depth * 0.18;
			add(drop);
			drops.push(drop);
		}
		for (i in 0...18)
		{
			var splash = GardenUI.box(0, 0, 26, 8, 0xFFD6E4FF, 8);
			splash.alpha = 0;
			add(splash);
			splashes.push(splash);
		}
		title = txt('', 0, 28, 1280, 72);
		leftArrow = GardenUI.roundArrow(180, 255, true);
		add(leftArrow);
		rightArrow = GardenUI.roundArrow(980, 255, false);
		add(rightArrow);
		pic(shaderSky != null ? 'MENUORIGINS/salir' : 'MENU/salir');

		setBackground(0);
		showList(0);
		music('ambiente');
		openCloud();
	}

	function track():Track
		return SongBook.WEEKS[week].tracks[choice];

	// Tema del cielo: en la lista según la hora, en una semana según la canción
	function themeFor(index:Int):Int
	{
		if (inWeek) return index + 1;
		var hour = Date.now().getHours();
		return hour >= 6 && hour < 17 ? 0 : hour >= 17 && hour < 19 ? 1 : 2;
	}

	function setBackground(index:Int)
	{
		if (index == current) return;
		if (current >= 0 && shaderSky == null)
		{
			oldSky.loadGraphic(Paths.image('FONDO/cielo/' + skies[current]));
			oldGrass.loadGraphic(Paths.image('FONDO/cesped/' + grasses[current]));
		}
		current = index;
		if (shaderSky == null)
		{
			sky.loadGraphic(Paths.image('FONDO/cielo/' + skies[index]));
			grass.loadGraphic(Paths.image('FONDO/cesped/' + grasses[index]));
		}
		var fading:Array<FlxSprite> = shaderSky == null ? [oldSky, oldGrass] : [];
		for (old in fading)
		{
			FlxTween.cancelTweensOf(old);
			old.visible = old.graphic != null;
			old.alpha = 1;
			FlxTween.tween(old, {alpha: 0}, 0.7, {ease: FlxEase.quadInOut});
		}
		for (i in 0...(shaderSky == null ? 8 : 0))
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
		for (splash in splashes) splash.visible = index == 2;
		mist.visible = index == 2;
		if (rainSound != null)
		{
			rainSound.stop();
			rainSound = null;
		}
		if (index == 2 && Paths.fileExists('sounds/lluvia.ogg', openfl.utils.AssetType.SOUND))
			rainSound = FlxG.sound.play(Paths.sound('lluvia'), 0.35, true);
	}

	function keep<T:FlxSprite>(s:T):T
	{
		items.push(s);
		return s;
	}

	function box(x:Float, y:Float, width:Int, height:Int, color:FlxColor, radius:Int = 30):FlxSprite
	{
		var s = keep(GardenUI.box(x, y, width, height, color, radius));
		add(s);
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
		pills = [];
		disc = label = portrait = null;
		songText = null;
		reveal = -1;
	}

	// Icono de la canción (primer cuadro de icons/icon-nombre)
	function face(name:String, x:Float, y:Float, size:Int):FlxSprite
	{
		var s = keep(new FlxSprite(x, y));
		var key = 'icons/icon-' + name;
		if (!Paths.fileExists('images/' + key + '.png', openfl.utils.AssetType.IMAGE)) key = 'icons/icon-face';
		var image = Paths.image(key);
		s.loadGraphic(image, true, image.height, image.height);
		s.setGraphicSize(size, size);
		s.updateHitbox();
		add(s);
		return s;
	}

	function normalSound()
	{
		if (FlxG.sound.music == null) return;
		#if FLX_PITCH FlxG.sound.music.pitch = 1; #end
		if (FlxG.sound.music.playing) FlxG.sound.music.volume = 0.7;
	}

	function newBadge(x:Float, y:Float)
	{
		var back = box(x, y, 110, 46, 0xFFFF7A1A, 20);
		var word = keep(txt('NEW', x, y + 6, 110, 30));
		word.color = 0xFFFFE44D;
		for (s in [back, cast(word, FlxSprite)])
			FlxTween.tween(s.scale, {x: 1.15, y: 1.15}, 0.4, {type: PINGPONG, ease: FlxEase.sineInOut});
	}

	function showList(step:Int)
	{
		clearItems();
		startX = -1;
		title.font = Paths.font('Loading.ttf');
		title.text = '- FREEPLAY -';
		title.y = 28;

		var weeks = SongBook.WEEKS;
		var tracks = weeks[week].tracks;
		var score = 0;
		var rating:Float = 0;
		var done = 0;
		var anyNew = false;
		for (t in tracks)
		{
			score += SongBook.score(t.id);
			if (SongBook.isNew(t.id)) anyNew = true;
			if (SongBook.passed(t.id))
			{
				rating += SongBook.rating(t.id);
				done++;
			}
		}
		if (done > 0) rating /= done;

		// Las semanas vecinas asoman a los lados
		for (side in [-1, 1])
		{
			var other = weeks[FlxMath.wrap(week + side, 0, weeks.length - 1)];
			var x = side < 0 ? 25 : 1105;
			var rim = box(x, 250, 150, 150, 0xFF0B1E4A, 150);
			var fill = box(x + 8, 258, 134, 134, other.tracks[0].color, 134);
			var icon = face(other.tracks[0].icon, x + 25, 275, 100);
			if (SongBook.hidden(other.tracks[0].id)) icon.color = 0xFF111111;
			for (part in [rim, fill, icon])
			{
				var end = part.x;
				part.x = end + step * 250;
				part.alpha = 0.85;
				FlxTween.tween(part, {x: end}, 0.35, {ease: FlxEase.quartOut});
			}
		}

		var front:Array<FlxSprite> = [];
		// Semana completa: borde dorado que brilla
		if (done == tracks.length)
		{
			var gold = box(292, 122, 696, 376, FlxColor.WHITE, 56);
			gold.color = 0xFFFFC928;
			FlxTween.color(gold, 0.7, 0xFFFFC928, 0xFFFFF3A0, {type: PINGPONG});
			front.push(gold);
		}
		var color = tracks[0].color;
		front.push(box(308, 138, 664, 344, 0xFF0B1E4A, 90));
		front.push(box(318, 148, 644, 324, 0xFFB5784A, 78));
		front.push(box(344, 170, 592, 204, 0xFF0B1E4A, 60));
		front.push(box(350, 176, 580, 192, color, 52));
		front.push(box(370, 186, 540, 40, 0x33FFFFFF, 40));
		// Iconos grandes en el centro
		var size = tracks.length > 1 ? 180 : 200;
		for (i in 0...tracks.length)
		{
			var x = 640 - tracks.length * (size + 30) / 2 + i * (size + 30) + 15;
			var icon = face(tracks[i].icon, x, 272 - size / 2, size);
			if (SongBook.hidden(tracks[i].id)) icon.color = 0xFF111111;
			front.push(icon);
		}
		// Hojas en las esquinas
		for (leaf in [[296, 140, -35], [330, 122, 15], [940, 450, 150], [906, 468, 200]])
		{
			var s = box(leaf[0], leaf[1], 58, 30, 0xFF8BD44A, 30);
			s.angle = leaf[2];
			front.push(s);
		}
		for (s in front)
		{
			var x = s.x;
			s.x = x + step * 720;
			FlxTween.tween(s, {x: x}, 0.45, {ease: FlxEase.backOut});
		}
		if (anyNew) newBadge(875, 130);

		var name = weeks[week].name;
		var gap = name.length > 10 ? 38 : 52;
		var start = 640 - name.length * gap / 2;
		for (i in 0...name.length)
		{
			var letter = keep(txt(name.charAt(i), start + i * gap - 4, 420, 60, gap > 40 ? 60 : 46));
			letter.alpha = 0;
			FlxTween.tween(letter, {alpha: 1, y: 390}, 0.25, {startDelay: 0.1 + i * 0.03, ease: FlxEase.backOut});
		}

		box(314, 496, 652, 102, 0xFF0B1E4A, 50);
		box(322, 504, 636, 86, 0xFF8A5A34, 42);
		box(638, 512, 4, 68, FlxColor.WHITE, 0);
		keep(txt('PUNTOS', 330, 505, 300, 28));
		keep(txt('PRECISION', 650, 505, 300, 28));
		keep(txt(Std.string(score), 330, 540, 300, 38, 'numeros.ttf'));
		keep(txt(Math.floor(rating * 100) + '%', 650, 540, 300, 38, 'numeros.ttf'));

		keep(txt(done + ' de ' + tracks.length + ' completadas', 320, 604, 640, 26, 'vcr.ttf'));
		for (i in 0...weeks.length)
		{
			var on = i == week;
			box(640 - weeks.length * 25 + i * 50 + 12, 648, 26, 26, on ? 0xFFFFE44D : 0x99FFFFFF, 26);
		}
	}

	function showWeek()
	{
		clearItems();
		var tracks = SongBook.WEEKS[week].tracks;
		var song = track();
		var secret = SongBook.hidden(song.id);
		setBackground(song.bg);
		title.font = Paths.font('Loading.ttf');
		title.text = SongBook.WEEKS[week].name;

		for (i in 0...tracks.length)
		{
			var t = tracks[i];
			var on = i == choice;
			var y = tracks.length == 1 ? 292 : 225 + i * 120;
			var rim = box(193, y - 7, 674, 104, on ? 0xFF0B1E4A : 0x660B1E4A, 100);
			var pill = box(200, y, 660, 90, on ? 0xFF8A5A34 : 0xAA5A3A22, 88);
			pills.push(pill);
			var icon = face(t.icon, 55, y - 20, 130);
			if (SongBook.hidden(t.id)) icon.color = 0xFF222222;
			var text = SongBook.hidden(t.id) ? SongBook.scramble(t.name) : t.name;
			var name = keep(txt(text, 210, y + 20, 640, t.name.length > 12 ? 38 : 52, t.font));
			name.color = on ? 0xFFFFE44D : 0xFFBBBBBB;
			if (on) songText = name;
			if (SongBook.isNew(t.id)) newBadge(770, y - 18);
			for (s in [pill, icon, cast(name, FlxSprite)]) s.alpha = on ? 1 : 0.6;
		}

		disc = keep(pic('fpui/disc', 960, 200));
		label = keep(pic('fpui/label', 1040, 280));
		label.color = song.color;
		box(882, 182, 296, 296, 0xFF0B1E4A, 296);
		box(892, 192, 276, 276, song.color, 276);
		box(930, 205, 200, 60, 0x33FFFFFF, 60);
		portrait = face(song.icon, 920, 220, 220); // dentro del círculo
		portraitSize = portrait.scale.x;
		if (secret) portrait.color = 0xFF111111;
		keep(txt(song.diff.toUpperCase(), 870, 143, 320, 36));
		keep(txt('PUNTOS', 850, 490, 360, 28));
		keep(txt(Std.string(SongBook.score(song.id)), 850, 526, 360, 36, 'numeros.ttf'));
		FlxTween.tween(disc, {x: 1020}, 0.5, {startDelay: 0.2, ease: FlxEase.backOut});
		FlxTween.tween(label, {x: 1100}, 0.5, {startDelay: 0.2, ease: FlxEase.backOut});

		normalSound();
		music(song.music, 0.7);

		// Primera vez que vuelves después de pasar un secreto: las letras se ordenan
		var seen:Array<String> = FlxG.save.data.revealed == null ? [] : FlxG.save.data.revealed;
		if (song.secret && !secret && seen.indexOf(song.id) < 0)
		{
			seen.push(song.id);
			FlxG.save.data.revealed = seen;
			FlxG.save.flush();
			reveal = 0;
			sfx('confirmMenu');
		}
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		beat(elapsed);
		boost = Math.max(0, boost - elapsed * 2);
		if (shaderSky != null)
		{
			var theme = themeFor(current);
			shaderSky.setTheme(theme);
			grass.color = [0xFFFFFFFF, 0xFFFFC7A8, 0xFF6F78C8, 0xFF5A6482][theme];
		}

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
		grass.x = oldGrass.x = Math.sin(clock * 1.2) * 6;
		title.scale.set(1 + hit * 0.07, 1 + hit * 0.07);
		for (i in 0...24)
		{
			bars[i].visible = inWeek;
			if (!inWeek) continue;
			var target = 540 - Math.min(200, level(Math.abs(i - 11.5) * 0.025) * 420);
			bars[i].y += (target - bars[i].y) * (target < bars[i].y ? 0.5 : 0.15);
		}
		if (current == 2)
		{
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
				splash.scale.x += elapsed * 3;
				if (splash.alpha > 0 || !FlxG.random.bool(6)) continue;
				splash.setPosition(FlxG.random.int(-200, 1450), FlxG.random.int(590, 710));
				splash.scale.x = 0.3;
				splash.alpha = 0.7;
			}
			mist.alpha = 0.14 + Math.sin(clock) * 0.05;
			flashIn -= elapsed;
			if (flashIn <= 0)
			{
				flashIn = FlxG.random.int(5, 10);
				FlxG.camera.flash(0x59B9B4FF, 0.6);
				new FlxTimer().start(0.5, function(_) sfx('trueno' + FlxG.random.int(1, 3), 0.8));
			}
		}

		if (portrait != null) portrait.scale.set(portraitSize * (1 + hit * 0.09), portraitSize * (1 + hit * 0.09));
		if (disc != null)
		{
			disc.angle += elapsed * (busy ? 720 : 120);
			label.angle = disc.angle;
		}

		// Canción secreta: letras que cambian y música distorsionada
		if (inWeek && !busy && SongBook.hidden(track().id))
		{
			glitch -= elapsed;
			if (glitch <= 0)
			{
				glitch = FlxG.random.float(0.06, 0.22);
				if (songText != null) songText.text = SongBook.scramble(track().name);
				if (FlxG.sound.music != null)
				{
					#if FLX_PITCH FlxG.sound.music.pitch = FlxG.random.float(0.45, 1.5); #end
					FlxG.sound.music.volume = FlxG.random.bool(20) ? 0.1 : 0.7;
				}
			}
		}
		if (reveal >= 0 && songText != null)
		{
			reveal += elapsed;
			var real = track().name;
			var n = Std.int(Math.min(1, reveal / 1.5) * real.length);
			songText.text = real.substr(0, n) + SongBook.scramble(real).substr(n);
			if (reveal >= 1.5) reveal = -1;
		}

		leftArrow.visible = rightArrow.visible = !inWeek;
		if (busy) return;

		var mx = FlxG.mouse.x;
		var my = FlxG.mouse.y;
		var tap = FlxG.mouse.justPressed;
		var tapLeft = tap && !inWeek && mx > 160 && mx < 300 && my > 230 && my < 400;
		var tapRight = tap && !inWeek && mx > 980 && mx < 1120 && my > 230 && my < 400;

		if (controls.BACK || (tap && mx > 1100 && my > 550))
		{
			sfx('cancelMenu');
			if (inWeek)
			{
				inWeek = false;
				normalSound();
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
		else if (!inWeek)
		{
			if (tap && !tapLeft && !tapRight) startX = mx;
			var swipe = 0;
			var chosen = false;
			if (FlxG.mouse.justReleased && startX >= 0)
			{
				if (Math.abs(mx - startX) > 80) swipe = mx < startX ? 1 : -1;
				else chosen = mx > 320 && mx < 960 && my > 150 && my < 470;
				startX = -1;
			}
			if (controls.UI_LEFT_P || controls.UI_RIGHT_P || tapLeft || tapRight || swipe != 0)
			{
				var step = controls.UI_RIGHT_P || tapRight || swipe > 0 ? 1 : -1;
				week = FlxMath.wrap(week + step, 0, SongBook.WEEKS.length - 1);
				boost = 1;
				boostDir = -step;
				sfx('scrollMenu');
				showList(step);
			}
			else if (controls.ACCEPT || chosen)
			{
				sfx('confirmMenu');
				inWeek = true;
				choice = 0;
				showWeek();
			}
		}
		else
		{
			var count = SongBook.WEEKS[week].tracks.length;
			if (count > 1 && (controls.UI_UP_P || controls.UI_DOWN_P))
			{
				choice = (choice + 1) % count;
				sfx('scrollMenu');
				showWeek();
				return;
			}
			if (tap)
				for (i in 0...pills.length)
					if (mx > 200 && mx < 860 && my > pills[i].y && my < pills[i].y + 90)
					{
						// Primer toque: elegir. Segundo: jugar
						if (i == choice) playSong();
						else
						{
							choice = i;
							sfx('scrollMenu');
							showWeek();
						}
						return;
					}
			if (controls.ACCEPT) playSong();
		}
	}

	function playSong()
	{
		var id = track().id;
		PlayState.storyWeek = 0;
		for (i in 0...WeekData.weeksList.length)
		{
			var data = WeekData.weeksLoaded.get(WeekData.weeksList[i]);
			for (entry in data.songs)
			{
				if (Paths.formatToSongPath(entry[0]) == id)
				{
					PlayState.storyWeek = i;
					WeekData.setDirectoryFromWeek(data);
				}
			}
		}

		try
		{
			Difficulty.list = [track().diff];
			Song.loadFromJson(Highscore.formatSong(id, 0), id);
			PlayState.storyDifficulty = 0;
		}
		catch (e:haxe.Exception)
		{
			title.text = 'FALTA EL CHART';
			return;
		}

		busy = true;
		normalSound();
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
