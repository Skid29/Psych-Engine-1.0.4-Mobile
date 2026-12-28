package states;

import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.group.FlxSpriteGroup;
import options.OptionsState;
import options.Option;
import options.BaseOptionsMenu;
import backend.StageData;

private typedef Row = {option:Option, group:FlxSpriteGroup, value:FlxText, knob:FlxSprite};

// Opciones con estilo de jardín: categorías en nubes y letreros
class RecoveredOptionsState extends MusicBeatState
{
	final names = ['Colores de notas', 'Controles', 'Ajustar retraso', 'Graficos', 'Visual', 'Juego', 'Idioma'];

	var clouds:Array<FlxSpriteGroup> = [];
	var rows:Array<Row> = [];
	var menu:BaseOptionsMenu;
	var title:FlxText;
	var description:FlxText;
	var backButton:FlxSpriteGroup;
	var fullText:String = '';
	var typed:Float = 0;

	var busy:Bool = false;
	var scroll:Float = 0;
	var touched:Row = null;
	var startX:Float = 0;
	var startY:Float = 0;
	var lastY:Float = 0;
	var moved:Bool = false;
	var sliding:Bool = false;
	var clock:Float = 0;

	override function create()
	{
		persistentUpdate = false;
		FlxG.mouse.visible = false;
		add(new GardenBackground());

		title = GardenUI.text('OPCIONES', 0, 30, 1280, 64);
		add(title);
		for (i in 0...names.length)
		{
			var x = i < 4 ? 60 + i * 300 : 210 + (i - 4) * 300;
			var y = i < 4 ? 170 : 370;
			var group = new FlxSpriteGroup(x, y);
			group.add(GardenUI.cloud(0, 0));
			var label = GardenUI.text(names[i], 10, 82, 240, 28);
			group.add(label);
			add(group);
			clouds.push(group);
			group.y -= 500;
			FlxTween.tween(group, {y: y}, 0.5, {startDelay: i * 0.07, ease: FlxEase.backOut});
		}

		description = GardenUI.text('', 140, 610, 1000, 26);
		add(description);
		backButton = new FlxSpriteGroup(20, 630);
		backButton.add(GardenUI.box(0, 0, 200, 70, 0xFF4C9A4C));
		backButton.add(GardenUI.text('VOLVER', 0, 18, 200, 32));
		add(backButton);
		ClientPrefs.saveSettings();
		super.create();
	}

	override function closeSubState()
	{
		super.closeSubState();
		ClientPrefs.saveSettings();
		persistentUpdate = false;
		busy = false;
	}

	function openCategory(index:Int)
	{
		var group = clouds[index];
		busy = true;
		FlxG.sound.play(Paths.sound('confirmMenu'));
		GardenUI.leaves(this, group.x + 130, group.y + 90);

		// La nube se infla, tapa la pantalla y se parte en dos
		var big = GardenUI.cloud(group.x, group.y);
		big.color = GardenUI.tint();
		add(big);
		var left = GardenUI.box(-300, 0, 942, 720, FlxColor.WHITE, 0);
		var right = GardenUI.box(640, 0, 942, 720, FlxColor.WHITE, 0);
		var name = GardenUI.text(names[index], 0, 320, 1280, 72);
		for (half in [left, right])
		{
			half.color = GardenUI.tint();
			half.alpha = 0;
			add(half);
		}
		name.alpha = 0;
		add(name);
		FlxTween.tween(big.scale, {x: 11, y: 11}, 0.35, {ease: FlxEase.quadIn});
		FlxTween.tween(left, {alpha: 1}, 0.15, {startDelay: 0.22});
		FlxTween.tween(right, {alpha: 1}, 0.15, {startDelay: 0.22});
		FlxTween.tween(name, {alpha: 1}, 0.12, {startDelay: 0.3, onComplete: function(_)
		{
			big.visible = false;
			show(index);
			// lo nuevo queda debajo de las mitades
			for (piece in [left, right, name])
			{
				remove(piece, true);
				add(piece);
			}
			FlxTween.tween(name, {alpha: 0}, 0.2, {startDelay: 0.15});
			FlxTween.tween(left, {x: -1300}, 0.35, {startDelay: 0.2, ease: FlxEase.quadIn});
			FlxTween.tween(right, {x: 1700}, 0.35, {startDelay: 0.2, ease: FlxEase.quadIn, onComplete: function(_)
			{
				for (piece in [big, left, right, name])
				{
					remove(piece, true);
					piece.destroy();
				}
				if (menu != null) busy = false;
			}});
		}});
	}

	function show(index:Int)
	{
		// Estos usan sus pantallas especiales del motor
		var special = true;
		switch (index)
		{
			case 0: openSubState(new options.NotesColorSubState());
			case 1: openSubState(new options.ControlsSubState());
			case 2: MusicBeatState.switchState(new options.NoteOffsetState());
			case 6: openSubState(new options.LanguageSubState());
			default: special = false;
		}
		if (special) return;

		for (cloud in clouds) cloud.visible = false;
		menu = switch (index)
		{
			case 3: new options.GraphicsSettingsSubState();
			case 4: new options.VisualsSettingsSubState();
			default: new options.GameplaySettingsSubState();
		}
		title.text = names[index];
		scroll = 0;
		var list:Array<Option> = @:privateAccess menu.optionsArray;
		for (i in 0...list.length)
		{
			var option = list[i];
			var group = new FlxSpriteGroup(190, 130 + i * 92);
			group.add(GardenUI.box(0, 0, 900, 80, 0xDD6B4A2B));
			var name = GardenUI.text(option.name, 24, 22, 430, 28);
			name.alignment = LEFT;
			group.add(name);
			var knob:FlxSprite = null;
			var value:FlxText;
			if (option.type == BOOL)
			{
				group.add(GardenUI.box(720, 18, 120, 44, 0xFF33251A, 44));
				knob = GardenUI.box(724, 22, 36, 36, FlxColor.WHITE, 36);
				group.add(knob);
				value = GardenUI.text('', 600, 22, 110, 28);
			}
			else if (option.type == STRING)
			{
				group.add(GardenUI.box(560, 12, 320, 56, 0xFF4C9A4C));
				value = GardenUI.text('', 560, 24, 320, 28);
			}
			else
			{
				group.add(GardenUI.box(480, 34, 280, 12, 0xFF33251A, 12));
				knob = GardenUI.box(480, 22, 36, 36, 0xFF7BC043, 36);
				group.add(knob);
				value = GardenUI.text('', 765, 22, 135, 28);
			}
			group.add(value);
			add(group);
			var row:Row = {option: option, group: group, value: value, knob: knob};
			rows.push(row);
			refresh(row);
			group.x += 1300;
			FlxTween.tween(group, {x: 190}, 0.45, {startDelay: 0.5 + Math.min(i, 6) * 0.07, ease: FlxEase.backOut});
		}
		// La descripción y el botón quedan por encima de la lista
		for (piece in [description, cast(backButton, FlxSprite)])
		{
			remove(piece, true);
			add(piece);
		}
	}

	function refresh(row:Row)
	{
		var option = row.option;
		var value:Dynamic = option.getValue();
		if (option.type == BOOL)
		{
			row.value.text = value == true ? 'SI' : 'NO';
			row.knob.x = row.group.x + (value == true ? 800 : 724);
			row.knob.color = value == true ? 0xFF7BC043 : 0xFFBBBBBB;
			return;
		}
		if (option.type == STRING)
		{
			row.value.text = '< ' + Std.string(value) + ' >';
			return;
		}
		var number:Float = value;
		var min:Float = option.minValue;
		var max:Float = option.maxValue;
		row.knob.x = row.group.x + 480 + 244 * (number - min) / (max - min);
		var shown:Float = option.type == PERCENT ? Math.round(number * 100) : Math.round(number * 100) / 100;
		row.value.text = StringTools.replace(StringTools.replace(option.displayFormat, '%v', '' + shown), '%d', '' + option.defaultValue);
	}

	function slide(row:Row)
	{
		var option = row.option;
		var min:Float = option.minValue;
		var max:Float = option.maxValue;
		var step:Float = option.changeValue;
		var ratio = FlxMath.bound((FlxG.mouse.x - row.group.x - 498) / 244, 0, 1);
		var number = FlxMath.bound(min + Math.round(ratio * (max - min) / step) * step, min, max);
		number = FlxMath.roundDecimal(number, option.type == INT ? 0 : option.decimals);
		var old:Float = option.getValue();
		if (number == old) return;
		option.setValue(option.type == INT ? Std.int(number) : number);
		refresh(row);
		option.change();
	}

	function tap(row:Row)
	{
		var option = row.option;
		GardenUI.leaves(this, FlxG.mouse.x, FlxG.mouse.y);
		FlxG.sound.play(Paths.sound('scrollMenu'));
		if (option.type == BOOL)
		{
			option.setValue(option.getValue() != true);
			refresh(row);
		}
		else
		{
			var step = FlxG.mouse.x < row.group.x + 720 ? -1 : 1;
			option.curOption = FlxMath.wrap(option.curOption + step, 0, option.options.length - 1);
			option.setValue(option.options[option.curOption]);
			refresh(row);
		}
		option.change(); // puede cambiar de pantalla: va al final
	}

	function closeCategory()
	{
		busy = true;
		FlxG.sound.play(Paths.sound('cancelMenu'));
		ClientPrefs.saveSettings();
		var left = GardenUI.box(-1300, 0, 942, 720, FlxColor.WHITE, 0);
		var right = GardenUI.box(1700, 0, 942, 720, FlxColor.WHITE, 0);
		for (half in [left, right])
		{
			half.color = GardenUI.tint();
			add(half);
		}
		FlxTween.tween(left, {x: -300}, 0.3, {ease: FlxEase.quadOut});
		FlxTween.tween(right, {x: 640}, 0.3, {ease: FlxEase.quadOut, onComplete: function(_)
		{
			for (row in rows)
			{
				FlxTween.cancelTweensOf(row.group);
				remove(row.group, true);
				row.group.destroy();
			}
			rows = [];
			menu.destroy();
			menu = null;
			title.text = 'OPCIONES';
			fullText = description.text = '';
			for (cloud in clouds) cloud.visible = true;
			FlxTween.tween(left, {alpha: 0}, 0.3);
			FlxTween.tween(right, {alpha: 0}, 0.3, {onComplete: function(_)
			{
				for (half in [left, right])
				{
					remove(half, true);
					half.destroy();
				}
				busy = false;
			}});
		}});
	}

	function leave()
	{
		busy = true;
		FlxG.sound.play(Paths.sound('cancelMenu'));
		ClientPrefs.saveSettings();
		if (OptionsState.onPlayState)
		{
			StageData.loadDirectory(PlayState.SONG);
			LoadingState.loadAndSwitchState(new PlayState());
			FlxG.sound.music.volume = 0;
		}
		else FlxG.camera.fade(FlxColor.BLACK, 0.3, false, function() MusicBeatState.switchState(new RecoveredMenuState()));
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		clock += elapsed;
		for (i in 0...clouds.length)
			clouds[i].offset.y = Math.sin(clock * 2 + i) * 6;

		if (typed < fullText.length)
		{
			typed += elapsed * 60;
			description.text = fullText.substr(0, Std.int(typed));
		}
		if (busy || subState != null) return;

		var x = FlxG.mouse.x;
		var y = FlxG.mouse.y;
		var onBack = x < 230 && y > 620;

		if (controls.BACK || (FlxG.mouse.justPressed && onBack))
		{
			if (menu != null) closeCategory();
			else leave();
			return;
		}

		if (menu == null)
		{
			if (FlxG.mouse.justPressed)
				for (i in 0...clouds.length)
				{
					var c = clouds[i];
					if (x > c.x && x < c.x + 260 && y > c.y && y < c.y + 150)
					{
						openCategory(i);
						return;
					}
				}
			return;
		}

		if (FlxG.mouse.justPressed)
		{
			startX = x;
			startY = lastY = y;
			moved = sliding = false;
			touched = null;
			for (row in rows)
				if (y > row.group.y && y < row.group.y + 80 && y < 600) touched = row;
			if (touched != null)
			{
				var option = touched.option;
				sliding = option.type != BOOL && option.type != STRING && x > touched.group.x + 460 && x < touched.group.x + 780;
				fullText = option.description;
				typed = 0;
			}
		}
		if (FlxG.mouse.pressed)
		{
			if (Math.abs(x - startX) > 15 || Math.abs(y - startY) > 15) moved = true;
			if (sliding) slide(touched);
			else if (moved)
			{
				// Arrastrar para ver más ajustes
				var limit = Math.max(0, rows.length * 92 - 470);
				scroll = FlxMath.bound(scroll - (y - lastY), 0, limit);
				for (i in 0...rows.length) rows[i].group.y = 130 + i * 92 - scroll;
			}
			lastY = y;
		}
		for (row in rows) row.group.visible = row.group.y > 70 && row.group.y < 540;
		if (FlxG.mouse.justReleased && touched != null)
		{
			var row = touched;
			touched = null;
			if (!moved && (row.option.type == BOOL || row.option.type == STRING)) tap(row);
		}
	}

	override function destroy()
	{
		if (menu != null) menu.destroy();
		menu = null;
		super.destroy();
	}
}
