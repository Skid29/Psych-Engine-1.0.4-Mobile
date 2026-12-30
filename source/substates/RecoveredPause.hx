package substates;

import flixel.FlxSprite;
import flixel.text.FlxText;
import backend.WeekData;
import backend.Song;
import objects.HealthIcon;
import options.OptionsState;
import states.Stickers;
import states.RecoveredBase;

// Menú de pausa propio
class RecoveredPause extends MusicBeatSubstate
{
	final options = ['RESUME', 'RESTART', 'OPTIONS', 'CHART EDITOR', 'EXIT'];

	var selected:Int = 0;
	var font:String;
	var clock:Float = 0;
	var texts:Array<FlxText> = [];
	var bars:Array<FlxSprite> = [];
	var icons:Array<HealthIcon> = [];
	var disc:FlxSprite;
	var label:FlxSprite;
	var bot:FlxText;
	var practice:FlxText;
	var pauseMusic:FlxSound;
	var question:Array<FlxSprite> = [];
	var leaving:Bool = false;
	var songTime:Float = 0;
	var songVolume:Float = 1;
	var cam:FlxCamera;
	var back:FlxSprite;
	var title:FlxText;
	var side:Array<FlxSprite> = [];
	var pop:Float = 0;

	override function create()
	{
		var game = PlayState.instance;
		cam = game.camOther;
		cameras = [cam];
		font = Paths.formatToSongPath(Song.loadedSongName) == 'suffering-siblings' ? 'dash.ttf' : 'Loading.ttf';

		back = rect(-300, 0, 1880, 720, 0xFF220033);
		back.alpha = 0;
		FlxTween.tween(back, {alpha: 0.7}, 0.5);

		for (i in 0...12)
		{
			var bar = rect(i * 80, 720, 74, 160, 0xFF8A4FBF);
			bar.alpha = 0.8;
			bars.push(bar);
		}

		title = text('PAUSED', 0, -100, 960, 64);
		title.scale.set(2, 2);
		FlxTween.tween(title, {y: 50}, 0.6, {ease: FlxEase.backOut});
		FlxTween.tween(title.scale, {x: 1, y: 1}, 0.6, {ease: FlxEase.quartOut});
		for (i in 0...options.length)
		{
			var t = text(options[i], -700, 180 + i * 100, 600, 56);
			t.alignment = LEFT;
			texts.push(t);
		}
		highlight(true);

		// Panel de la derecha
		side = [rect(960, 0, 320, 720, 0xCC2E1245)];
		side.push(text('BOTPLAY', 960, 15, 320, 36));
		bot = text('', 960, 65, 320, 36);
		side.push(bot);
		side.push(text('PRACTICE', 960, 140, 320, 32));
		practice = text('', 960, 190, 320, 36);
		side.push(practice);
		disc = picture('disco', 1035, 285);
		label = picture('etiqueta', 1035, 285);
		side.push(disc);
		side.push(label);
		var names = [game.dad.healthIcon, game.boyfriend.healthIcon];
		for (i in 0...2)
		{
			var icon = new HealthIcon(names[i], i == 1); // el jugador mira al rival
			icon.setPosition(975 + i * 140, 480);
			icon.cameras = [cam];
			add(icon);
			icons.push(icon);
			side.push(icon);
		}
		var id = Paths.formatToSongPath(Song.loadedSongName);
		var shown = states.SongBook.hidden(id) ? states.SongBook.scramble(PlayState.SONG.song) : PlayState.SONG.song;
		side.push(text(shown, 960, 640, 320, 30));
		for (i in 0...side.length)
		{
			var s = side[i];
			var x = s.x;
			s.x += 360;
			FlxTween.tween(s, {x: x}, 0.55, {startDelay: i * 0.04, ease: FlxEase.backOut});
		}
		FlxTween.num(0, 1, 0.5, {startDelay: 0.4, ease: FlxEase.backOut}, function(v:Float) pop = v);
		refreshPanel();

		// La canción se apaga poco a poco
		if (!game.startingSong && FlxG.sound.music != null)
		{
			songTime = FlxG.sound.music.time;
			songVolume = FlxG.sound.music.volume;
			FlxG.sound.music.resume();
		}
		pauseMusic = FlxG.sound.play(Paths.sound('pausa'), 0.05, true);
		super.create();
	}

	function rect(x:Float, y:Float, width:Int, height:Int, color:FlxColor):FlxSprite
	{
		var s = new FlxSprite(x, y).makeGraphic(width, height, color);
		s.cameras = [cam];
		add(s);
		return s;
	}

	function picture(path:String, x:Float, y:Float):FlxSprite
	{
		var s = new FlxSprite(x, y).loadGraphic(Paths.image(path));
		s.cameras = [cam];
		add(s);
		return s;
	}

	function text(value:String, x:Float, y:Float, width:Float, size:Int):FlxText
	{
		var t = new FlxText(x, y, width, value, size);
		t.setFormat(Paths.font(font), size, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		t.borderSize = 3;
		t.cameras = [cam];
		add(t);
		return t;
	}

	function highlight(entering:Bool = false)
	{
		for (i in 0...texts.length)
		{
			var on = i == selected;
			texts[i].color = on ? FlxColor.YELLOW : FlxColor.WHITE;
			FlxTween.cancelTweensOf(texts[i]);
			FlxTween.tween(texts[i], {x: on ? 140 : 80, alpha: on ? 1 : 0.6}, entering ? 0.5 : 0.25,
				{startDelay: entering ? 0.1 + i * 0.09 : 0, ease: FlxEase.backOut});
			FlxTween.cancelTweensOf(texts[i].scale);
			FlxTween.tween(texts[i].scale, {x: on ? 1.12 : 1, y: on ? 1.12 : 1}, 0.25, {ease: FlxEase.backOut});
		}
	}

	function refreshPanel()
	{
		var game = PlayState.instance;
		bot.text = game.cpuControlled ? 'ON' : 'OFF';
		practice.text = game.practiceMode ? 'ON' : 'OFF';
		game.botplayTxt.visible = game.cpuControlled;
	}

	function restoreSong()
	{
		var music = FlxG.sound.music;
		if (PlayState.instance.startingSong || music == null) return;
		music.pause();
		music.time = songTime;
		music.volume = songVolume;
		#if FLX_PITCH music.pitch = PlayState.instance.playbackRate; #end
	}

	var fade:Float = 0;

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		clock += elapsed;

		if (!leaving && fade < 1 && !PlayState.instance.startingSong && FlxG.sound.music != null)
		{
			fade = Math.min(1, fade + elapsed / 2);
			FlxG.sound.music.volume = songVolume * (1 - fade);
			#if FLX_PITCH FlxG.sound.music.pitch = PlayState.instance.playbackRate * (1 - 0.4 * fade); #end
			if (fade >= 1) FlxG.sound.music.pause();
		}
		if (!leaving && pauseMusic.volume < 0.8) pauseMusic.volume += elapsed * 0.1;

		for (i in 0...bars.length)
		{
			if (leaving) break;
			var target = 720 - (8 + Math.min(160, RecoveredBase.levelOf(pauseMusic, i * 0.03) * 420));
			bars[i].y += (target - bars[i].y) * Math.min(1, elapsed * 18);
		}
		disc.angle = label.angle = clock * 90;
		var jump = 1 - (clock * 100 / 60) % 1;
		for (icon in icons) icon.scale.set(pop * (1 + 0.18 * jump * jump), pop * (1 + 0.18 * jump * jump));

		if (leaving || Stickers.busy) return;

		var touched = FlxG.mouse.justPressed;
		var point = FlxG.mouse.getScreenPosition(cam);

		if (question.length > 0)
		{
			if (touched && point.y > 380 && point.y < 500 && point.x > 340 && point.x < 600) quit();
			else if (controls.BACK || (touched && point.y > 380 && point.y < 500 && point.x > 680 && point.x < 940))
			{
				for (s in question)
				{
					FlxTween.cancelTweensOf(s);
					remove(s, true);
					s.destroy();
				}
				question = [];
			}
			return;
		}

		if (controls.UI_UP_P || controls.UI_DOWN_P)
		{
			selected = FlxMath.wrap(selected + (controls.UI_UP_P ? -1 : 1), 0, options.length - 1);
			FlxG.sound.play(Paths.sound('scrollMenu'));
			highlight();
		}
		if (touched)
		{
			if (point.x >= 960)
			{
				var game = PlayState.instance;
				if (point.y < 120) game.cpuControlled = !game.cpuControlled;
				else if (point.y < 250) game.practiceMode = !game.practiceMode;
				else return;
				FlxG.sound.play(Paths.sound('scrollMenu'));
				refreshPanel();
				return;
			}
			for (i in 0...options.length)
			{
				if (point.x > 60 && point.x < 700 && point.y > 170 + i * 100 && point.y < 260 + i * 100)
				{
					selected = i;
					highlight();
					choose();
					return;
				}
			}
		}
		else if (controls.ACCEPT) choose();
	}

	function choose()
	{
		var game = PlayState.instance;
		FlxG.sound.play(Paths.sound('scrollMenu'));
		if (options[selected] == 'EXIT')
		{
			var pieces = states.GardenUI.exitSign('YA TE VAS');
			for (i in 0...pieces.length)
			{
				var piece = pieces[i];
				piece.cameras = [cam];
				add(piece);
				question.push(piece);
				if (i == 0) continue;
				var y = piece.y;
				piece.y = y - 700;
				FlxTween.tween(piece, {y: y}, 0.45, {ease: FlxEase.backOut});
			}
			return;
		}

		leaving = true;
		animateOut(run);
	}

	// Todo sale de la pantalla antes de hacer lo elegido
	function animateOut(done:Void->Void)
	{
		for (i in 0...texts.length)
		{
			FlxTween.cancelTweensOf(texts[i]);
			FlxTween.tween(texts[i], {x: -700, alpha: 0}, 0.3, {startDelay: i * 0.04, ease: FlxEase.backIn});
		}
		for (s in side)
		{
			FlxTween.cancelTweensOf(s);
			FlxTween.tween(s, {x: s.x + 360}, 0.4, {ease: FlxEase.backIn});
		}
		for (bar in bars) FlxTween.tween(bar, {y: 720}, 0.35, {ease: FlxEase.quadIn});
		FlxTween.cancelTweensOf(title);
		FlxTween.tween(title, {y: -110}, 0.35, {ease: FlxEase.backIn});
		FlxTween.cancelTweensOf(back);
		FlxTween.tween(back, {alpha: 0}, 0.5);
		FlxTween.tween(pauseMusic, {volume: 0}, 0.45, {onComplete: function(_) done()});
	}

	function run()
	{
		var game = PlayState.instance;
		restoreSong();
		pauseMusic.stop();
		switch (options[selected])
		{
			case 'RESUME':
				close();
			case 'RESTART':
				game.add(new states.Rewind());
				close();
			case 'OPTIONS':
				game.paused = true;
				game.vocals.volume = 0;
				game.canResync = false;
				MusicBeatState.switchState(new OptionsState());
				if (ClientPrefs.data.pauseMusic != 'None')
					FlxG.sound.playMusic(Paths.music(Paths.formatToSongPath(ClientPrefs.data.pauseMusic)), 0.5);
				OptionsState.onPlayState = true;
			case 'CHART EDITOR':
				game.openChartEditor();
		}
	}

	function quit()
	{
		var game = PlayState.instance;
		leaving = true;
		pauseMusic.stop();
		PlayState.deathCounter = 0;
		PlayState.seenCutscene = false;
		PlayState.changedDifficulty = false;
		PlayState.chartingMode = false;
		game.canResync = false;
		FlxG.camera.followLerp = 0;
		Mods.loadTopMod();
		Stickers.toFreeplay();
	}

	override function destroy()
	{
		if (pauseMusic != null) pauseMusic.stop();
		super.destroy();
	}
}
