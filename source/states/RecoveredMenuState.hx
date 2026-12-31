package states;

import flixel.FlxSprite;
import flixel.text.FlxText;
import options.OptionsState;

class RecoveredMenuState extends RecoveredBase
{
	static var sawTitle:Bool = false;
	static var warned:Bool = false;
	var warning:Array<FlxSprite> = [];
	var warningText:FlxText;
	var warningButton:FlxText;
	var page:Int = 0;

	static final WARNING:Array<String> = [
		'Este mod de Friday Night Funkin\' está hecho con fines de entretenimiento y diversión. Sus canciones son covers y representan una interpretación de los personajes y sus historias.\n\nQueremos dejar claro que este proyecto no busca burlarse, ofender, desprestigiar ni faltar al respeto a ningún personaje, creador o comunidad.',
		'Pedimos que no se tome este mod como una forma de atacar o hacer comentarios negativos sobre el contenido original. Todo está realizado por diversión y como una muestra de creatividad y aprecio por estos personajes.\n\n¡Disfruta del mod y recuerda respetar el trabajo de los demás!'
	];
	public static var restarted:Bool = false; // se acaban de cambiar los mods

	// cielo/césped, nubes, datos de la nube PLAY y nubes del fondo
	var folder:String;
	var skyName:String;
	var grassName:String;
	var play:Array<Float>;
	var playColor:String;
	var cloudInfo:Array<Array<Dynamic>>;

	var clouds:Array<FlxSprite> = [];
	var playCloud:FlxSprite;
	var playText:FlxText;
	var logo:FlxSprite;
	var gear:FlxSprite;
	var exit:FlxSprite;
	var startText:FlxText;
	var ready:Bool = false;
	var onTitle:Bool = false;
	var profileBack:FlxSprite;
	var profile:FlxSprite;
	var profileText:FlxText;
	var question:Array<FlxSprite> = []; // ventana de "salir"

	function pickTheme()
	{
		var hour = Date.now().getHours();
		if (hour >= 6 && hour < 19)
		{
			folder = 'semanas/nubetarde'; skyName = 'semanas/cielotarde'; grassName = 'semanas/cespedtarde';
			play = [621, 365, 1.25]; playColor = 'FC9681';
			cloudInfo = [['cuatro', 464, 693, 11], ['tres', 61, 429, 16], ['dos', 448, 1088, 20]];
		}
		else if (hour >= 19)
		{
			folder = 'week1/nubenoche'; skyName = 'week1/cielonoche'; grassName = 'week1/cespednoche';
			play = [590, 374, 1.68]; playColor = '5C1797';
			cloudInfo = [['cuatro', 48, 524, 18], ['tres', 512, 775, 10], ['dos', 667, 1124, 22]];
		}
		else
		{
			folder = 'week2/nubeoscuro'; skyName = 'week2/cielooscuro'; grassName = 'week2/cespedoscuro';
			play = [614, 377, 1.7]; playColor = '2E0D4C';
			cloudInfo = [['cuatro', 3, 597, 15], ['tres', 519, 1053, 9], ['dos', 505, 1191, 19]];
		}
	}

	var grass:FlxSprite;

	// Menú con shaders: cielo, bosque y logo en 3 capas
	var shaderMenu:Bool = false;
	var logoWords:Array<FlxSprite> = [];
	var drops:Array<Float> = [0, 0];
	var playY:Float = 380;

	static function hourTheme():Int
	{
		var hour = Date.now().getHours();
		return hour >= 6 && hour < 17 ? 0 : hour >= 17 && hour < 19 ? 1 : 2;
	}

	function buildShaderMenu()
	{
		var theme = hourTheme();
		add(new ShaderSky(theme));
		// Las nubes dibujadas no se usan en este modo
		for (i in 0...3) clouds.push(new FlxSprite());
		playCloud = new FlxSprite();
		grass = pic('MENUORIGINS/cesped');
		grass.scale.x = 1.02 * ScreenFit.wide();
		grass.color = [0xFFFFFFFF, 0xFFFFC7A8, 0xFF6F78C8][theme];
		playY = 270;
		playText = txt('PLAY', 700, playY, 460, 110);
		playText.borderColor = 0xFF0B1E4A;
		playText.borderSize = 8;
		logo = pic('MENUORIGINS/logo1');
		logo.origin.set(368, 267);
		for (i in 0...2)
		{
			var word = pic('MENUORIGINS/logo' + (i + 2));
			word.origin.set(368, 267);
			logoWords.push(word);
			// Cada parte del logo cae por separado
			drops[i] = -600;
			FlxTween.num(-600, 0, 0.55, {startDelay: 0.9 + i * 0.3, ease: FlxEase.backOut}, function(v:Float) drops[i] = v);
		}
		gear = pic('MENUORIGINS/opciones');
		gear.origin.set(130, 617);
		exit = pic('MENUORIGINS/salir');
		exit.origin.set(1192, 635);
	}

	function buildClassic()
	{
		pic('FONDO/cielo/' + skyName).scale.x = ScreenFit.wide();
		for (data in cloudInfo) clouds.push(pic('FONDO/nubes/' + folder + data[0]));
		playCloud = pic('FONDO/nubes/' + folder + 'uno', 920 - play[0], 385 - play[1]);
		playCloud.origin.set(play[0], play[1]);
		grass = pic('FONDO/cesped/' + grassName);
		grass.scale.x = 1.02 * ScreenFit.wide();
		playText = txt('PLAY', 710, 380, 400, 56);
		logo = pic('MENU/logo');
		logo.origin.set(368, 267);
		gear = pic('MENU/opciones');
		gear.origin.set(100, 623);
		exit = pic('MENU/salir');
		exit.origin.set(1180, 630);
	}

	override function create()
	{
		if (restarted)
		{
			// La pantalla anterior ya no existe: ahora sí se puede limpiar
			restarted = false;
			Paths.clearStoredMemory();
			Paths.clearUnusedMemory();
		}
		super.create();
		pickTheme();
		shaderMenu = ShaderSky.enabled();
		if (shaderMenu) buildShaderMenu();
		else buildClassic();
		profileBack = new FlxSprite(1110, 20).makeGraphic(140, 140, 0x99000000);
		add(profileBack);
		profile = ProfileState.photo(ClientPrefs.data.profile, 1120, 25, 120);
		add(profile);
		profileText = txt('PERFIL', 1100, 128, 160, 26);
		startText = txt('TOCA PARA EMPEZAR', 240, 560, 800, 44);
		startText.visible = false;

		onTitle = !sawTitle;
		sawTitle = true;

		grass.y = 300;
		FlxTween.tween(grass, {y: 0}, 0.7, {ease: FlxEase.backOut});
		for (i in 0...3) clouds[i].x = (i % 2 == 0) ? -900 : 900;

		logo.y = -500;
		if (onTitle)
		{
			logo.x = 272;
			logo.scale.set(1.25, 1.25);
			playCloud.scale.set(0, 0);
			gear.scale.set(0, 0);
			exit.scale.set(0, 0);
			playText.alpha = 0;
			FlxTween.tween(logo, {y: 33}, 0.6, {startDelay: 0.5, ease: FlxEase.backOut,
				onComplete: function(_) startText.visible = true});
		}
		else
		{
			FlxTween.tween(logo, {y: 0}, 0.6, {startDelay: 0.3, ease: FlxEase.backOut});
			popButtons(0.6);
		}

		music('ambiente');
		openCloud();
		if (!warned) showWarning();
	}

	function popButtons(delay:Float)
	{
		playCloud.scale.set(0, 0);
		gear.scale.set(0, 0);
		exit.scale.set(0, 0);
		playText.alpha = 0;
		FlxTween.tween(playCloud.scale, {x: play[2], y: play[2]}, 0.5, {startDelay: delay, ease: FlxEase.backOut});
		FlxTween.tween(playText, {alpha: 1}, 0.3, {startDelay: delay});
		FlxTween.tween(gear.scale, {x: 1, y: 1}, 0.4, {startDelay: delay + 0.2, ease: FlxEase.backOut});
		FlxTween.tween(exit.scale, {x: 1, y: 1}, 0.4, {startDelay: delay + 0.3, ease: FlxEase.backOut,
			onComplete: function(_) ready = true});
	}

	function tapped(x1:Float, y1:Float, x2:Float, y2:Float):Bool
		return FlxG.mouse.justPressed && FlxG.mouse.x >= x1 && FlxG.mouse.x <= x2 && FlxG.mouse.y >= y1 && FlxG.mouse.y <= y2;

	function box(x:Float, y:Float, width:Int, height:Int, color:FlxColor)
	{
		var s = new FlxSprite(x, y).makeGraphic(width, height, color);
		add(s);
		question.push(s);
	}

	function askExit()
	{
		box(-300, 0, 1880, 720, 0xAA000000);
		var sign:Array<FlxSprite> = [
			GardenUI.box(390, -40, 14, 240, 0xFFC9A66B, 8),
			GardenUI.box(876, -40, 14, 240, 0xFFC9A66B, 8),
			GardenUI.box(285, 165, 710, 370, 0xFF4A2F18, 46),
			GardenUI.box(300, 180, 680, 340, 0xFF9C6B3F, 36),
			GardenUI.box(320, 362, 640, 6, 0x664A2F18, 4),
			GardenUI.box(340, 390, 260, 100, 0xFFD64550, 40),
			GardenUI.box(680, 390, 260, 100, 0xFF4C9A4C, 40)
		];
		var friend = ProfileState.photo(ClientPrefs.data.profile, 575, 95, 130);
		friend.color = 0xFF9999BB; // triste por la despedida
		friend.angle = -12;
		sign.push(friend);
		for (s in sign)
		{
			add(s);
			question.push(s);
		}
		var texts:Array<FlxSprite> = [
			txt('YA TE VAS', 300, 232, 680, 54),
			txt('SEGURO QUIERES SALIR', 300, 305, 680, 34),
			txt('SI', 340, 415, 260, 48),
			txt('NO', 680, 415, 260, 48)
		];
		for (t in texts) question.push(t);
		// Cae todo junto y se balancea
		for (s in sign.concat(texts))
		{
			var y = s.y;
			s.y = y - 700;
			FlxTween.tween(s, {y: y}, 0.45, {ease: FlxEase.backOut});
		}
	}

	function closeQuestion()
	{
		for (s in question)
		{
			FlxTween.cancelTweensOf(s);
			remove(s, true);
			s.destroy();
		}
		question = [];
	}

	function warningPiece<T:FlxSprite>(s:T):T
	{
		add(s);
		warning.push(s);
		return s;
	}

	function showWarning()
	{
		warningPiece(GardenUI.box(-300, 0, 1880, 720, 0xF2160A2C, 0));
		// Luces flotando
		for (i in 0...14)
		{
			var size = FlxG.random.int(10, 26);
			var light = warningPiece(GardenUI.box(FlxG.random.int(0, 1270), FlxG.random.int(80, 700), size, size,
				[0xFFFFD54A, 0xFFFF7AA8, 0xFF7BE0FF][i % 3], size));
			light.alpha = 0.5;
			FlxTween.tween(light, {y: light.y - FlxG.random.int(40, 110), alpha: 0.1}, FlxG.random.float(1.2, 2.6), {type: PINGPONG, ease: FlxEase.sineInOut});
		}

		var card:Array<FlxSprite> = [
			warningPiece(GardenUI.box(102, 118, 1076, 476, 0xFFFFD54A, 70)),
			warningPiece(GardenUI.box(112, 128, 1056, 456, 0xFF3B1F66, 62))
		];
		var ribbon = warningPiece(GardenUI.box(300, 46, 680, 100, 0xFFFF5C8A, 100));
		var heading = warningPiece(txt('AVISO ANTES DE JUGAR', 300, 72, 680, 42, 'vcr.ttf'));
		warningText = warningPiece(txt(WARNING[0], 160, 185, 960, 32, 'vcr.ttf'));
		var button = warningPiece(GardenUI.box(440, 608, 400, 90, 0xFF5BBF4A, 90));
		warningButton = warningPiece(txt('SIGUIENTE', 440, 632, 400, 38, 'vcr.ttf'));

		// La tarjeta sube con rebote, la cinta cae y el botón late
		card.push(warningText);
		for (s in card)
		{
			var y = s.y;
			s.y = y + 700;
			FlxTween.tween(s, {y: y}, 0.6, {ease: FlxEase.backOut});
		}
		var top:Array<FlxSprite> = [ribbon, heading];
		for (s in top)
		{
			var y = s.y;
			s.y = y - 300;
			FlxTween.tween(s, {y: y}, 0.55, {startDelay: 0.35, ease: FlxEase.bounceOut});
		}
		var bottom:Array<FlxSprite> = [button, warningButton];
		for (s in bottom)
		{
			s.scale.set(0, 0);
			FlxTween.tween(s.scale, {x: 1, y: 1}, 0.4, {startDelay: 0.6, ease: FlxEase.backOut,
				onComplete: function(_) FlxTween.tween(s.scale, {x: 1.08, y: 1.08}, 0.6, {type: PINGPONG, ease: FlxEase.sineInOut})});
		}
	}

	// Siguiente página o cerrar el aviso
	function nextWarning()
	{
		sfx('confirmMenu');
		page++;
		if (page < WARNING.length)
		{
			warningText.text = WARNING[page];
			warningText.x = 1300;
			FlxTween.tween(warningText, {x: 160}, 0.45, {ease: FlxEase.backOut});
			warningButton.text = 'ENTENDIDO';
			return;
		}
		warned = true;
		var closing = warning;
		warning = [];
		for (s in closing)
		{
			FlxTween.cancelTweensOf(s);
			FlxTween.cancelTweensOf(s.scale);
			FlxTween.tween(s, {alpha: 0, y: s.y + 60}, 0.3, {onComplete: function(_)
			{
				remove(s, true);
				s.destroy();
			}});
		}
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		beat(elapsed);
		if (warning.length > 0)
		{
			if (controls.ACCEPT || (FlxG.mouse.justPressed && FlxG.mouse.y > 595 && FlxG.mouse.x > 400 && FlxG.mouse.x < 880))
				nextWarning();
			return;
		}
		for (i in 0...logoWords.length)
		{
			var word = logoWords[i];
			word.x = logo.x;
			word.y = logo.y + drops[i];
			word.scale.set(logo.scale.x, logo.scale.y);
		}
		if (shaderMenu && !onTitle && playText.visible)
		{
			playY = 270 + Math.sin(clock * 2) * 8;
			playText.scale.set(1 + hit * 0.1, 1 + hit * 0.1);
		}
		profile.visible = profileBack.visible = profileText.visible = !onTitle;

		if (question.length > 0)
		{
			if (tapped(340, 390, 600, 490))
			{
				closeQuestion();
				ready = false;
				sfx('confirmMenu');
				FlxG.camera.fade(FlxColor.BLACK, 0.5, false, function() lime.system.System.exit(0));
			}
			else if (controls.BACK || tapped(680, 390, 940, 490))
			{
				closeQuestion();
				sfx('cancelMenu');
			}
			return;
		}

		for (i in 0...3)
		{
			var left:Float = cloudInfo[i][1];
			var right:Float = cloudInfo[i][2];
			var speed:Float = cloudInfo[i][3];
			// Entrada suave y después avanzan sin parar
			if (clock < 1) clouds[i].x += -clouds[i].x * Math.min(1, elapsed * 6);
			else clouds[i].x += speed * elapsed;
			if (left + clouds[i].x > 1280 && clock > 1) clouds[i].x = -right;
			clouds[i].y = -hit * 7;
		}
		grass.x = Math.sin(clock * 1.2) * 6;

		if (onTitle)
		{
			startText.alpha = 0.6 + Math.sin(clock * 4) * 0.4;
			if (startText.visible && (FlxG.mouse.justPressed || controls.ACCEPT))
			{
				onTitle = false;
				startText.visible = false;
				sfx('confirmMenu');
				FlxG.camera.flash(0x99FFFFFF, 0.4);
				FlxTween.tween(logo, {x: 0, y: 0}, 0.8, {ease: FlxEase.smoothStepInOut});
				FlxTween.tween(logo.scale, {x: 1, y: 1}, 0.8);
				popButtons(0.45);
			}
			return;
		}
		if (!ready) return;

		logo.scale.set(1 + hit * 0.07, 1 + hit * 0.07);
		playCloud.scale.set(play[2] * (1 + hit * 0.06), play[2] * (1 + hit * 0.06));
		var float = Math.sin(clock * 2) * 9;
		playCloud.y = 385 - play[1] + float;
		playText.y = shaderMenu ? playY : 380 + float;
		exit.x = Math.sin(clock * 5) * 4;

		if (tapped(1110, 20, 1250, 165))
		{
			ready = false;
			sfx('confirmMenu');
			MusicBeatState.switchState(new ProfileState());
		}
		else if (controls.ACCEPT || tapped(650, shaderMenu ? 220 : 290, 1190, 470))
		{
			ready = false;
			sfx('confirmMenu');
			playText.visible = false;
			RecoveredBase.cloudPath = 'FONDO/nubes/' + folder + 'uno';
			RecoveredBase.cloudColor = playColor;
			RecoveredBase.cloudX = play[0];
			RecoveredBase.cloudY = play[1];
			FlxTween.tween(logo, {x: -800}, 0.6, {ease: FlxEase.backIn});
			closeCloud(function() MusicBeatState.switchState(new WeekSelectState()));
		}
		else if (tapped(0, 530, 200, 720))
		{
			ready = false;
			sfx('confirmMenu');
			OptionsState.onPlayState = false;
			FlxTween.tween(gear, {angle: gear.angle + 360}, 0.6, {ease: FlxEase.quadIn,
				onComplete: function(_) MusicBeatState.switchState(new OptionsState())});
		}
		else if (controls.BACK || tapped(1100, 550, 1260, 710))
		{
			sfx('scrollMenu');
			askExit();
		}
	}
}
