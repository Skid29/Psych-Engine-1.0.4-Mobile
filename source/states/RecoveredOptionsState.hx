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
	final names = ['Notas', 'Controles', 'Retraso', 'Graficos', 'Visual', 'Juego', 'Idioma'];

	var tabs:Array<FlxSpriteGroup> = [];
	var extras:Array<FlxSpriteGroup> = []; // Freeplay Classic y Mods
	var board:FlxSprite;
	var current:Int = -1;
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
	override function create()
	{
		persistentUpdate = false;
		FlxG.mouse.visible = false;
		add(new GardenBackground());

		title = GardenUI.text('OPCIONES', 0, 25, 1280, 56);
		add(title);
		board = GardenUI.box(320, 105, 940, 475, 0xCC3D2A18);
		add(board);

		for (i in 0...names.length)
		{
			var tab = button(names[i], 30, 108 + i * 70, 260, 62, 0xFF6B4A2B);
			tabs.push(tab);
			tab.x = -300;
			FlxTween.tween(tab, {x: 30}, 0.45, {startDelay: i * 0.05, ease: FlxEase.backOut});
		}
		var y = board.y;
		board.y = -500;
		FlxTween.tween(board, {y: y}, 0.55, {ease: FlxEase.backOut});

		description = GardenUI.text('', 320, 586, 940, 24);
		add(description);
		backButton = button('VOLVER', 30, 640, 260, 70, 0xFF4C9A4C);
		if (!OptionsState.onPlayState)
		{
			extras.push(button('Freeplay Classic', 400, 645, 370, 64, 0xFF2E6FA8));
			extras.push(button('Mods', 810, 645, 370, 64, 0xFF8844CC));
		}
		ClientPrefs.saveSettings();
		super.create();
		openCategory(3);
	}

	function button(name:String, x:Float, y:Float, width:Int, height:Int, color:FlxColor):FlxSpriteGroup
	{
		var group = new FlxSpriteGroup(x, y);
		group.add(GardenUI.box(0, 0, width, height, color));
		var label = GardenUI.text(name, 5, height / 2 - 20, width - 10, 32);
		while (label.textField.numLines > 1 && label.size > 20) label.size -= 2;
		group.add(label);
		add(group);
		return group;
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
		FlxG.sound.play(Paths.sound('scrollMenu'));
		// Estas usan sus pantallas especiales del motor
		switch (index)
		{
			case 0: openSubState(new options.NotesColorSubState()); return;
			case 1: openSubState(new options.ControlsSubState()); return;
			case 2: MusicBeatState.switchState(new options.NoteOffsetState()); return;
			case 6: openSubState(new options.LanguageSubState()); return;
			default:
		}
		if (index == current) return;
		current = index;
		busy = true;
		for (i in 0...tabs.length)
		{
			FlxTween.cancelTweensOf(tabs[i]);
			FlxTween.tween(tabs[i], {x: i == index ? 52.0 : 30.0}, 0.2, {ease: FlxEase.backOut});
			tabs[i].alpha = i == index ? 1 : 0.65;
		}
		clearRows();
		fullText = description.text = '';
		FlxTween.tween(board.scale, {x: 0}, 0.13, {ease: FlxEase.quadIn, onComplete: function(_)
		{
			show(index);
			FlxTween.tween(board.scale, {x: 1}, 0.18, {ease: FlxEase.backOut, onComplete: function(_) busy = false});
		}});
	}

	function clearRows()
	{
		for (row in rows)
		{
			FlxTween.cancelTweensOf(row.group);
			remove(row.group, true);
			row.group.destroy();
		}
		rows = [];
		if (menu != null) menu.destroy();
		menu = null;
		touched = null;
	}

	function show(index:Int)
	{
		menu = switch (index)
		{
			case 3: new options.GraphicsSettingsSubState();
			case 4: new options.VisualsSettingsSubState();
			default: new options.GameplaySettingsSubState();
		}
		// El motor hace un zoom al crear sus menús: aquí no hace falta
		FlxTween.cancelTweensOf(FlxG.camera);
		FlxG.camera.zoom = 1;
		scroll = 0;
		var list:Array<Option> = @:privateAccess menu.optionsArray;
		for (i in 0...list.length)
		{
			var option = list[i];
			var group = new FlxSpriteGroup(350, 120 + i * 90);
			group.add(GardenUI.box(0, 0, 880, 82, 0xEE6B4A2B));
			var name = GardenUI.text(option.name, 20, 20, 410, 34);
			name.alignment = LEFT;
			while (name.textField.numLines > 1 && name.size > 20) name.size -= 2;
			group.add(name);
			var knob:FlxSprite = null;
			var value:FlxText;
			if (option.type == BOOL)
			{
				group.add(GardenUI.box(700, 18, 120, 44, 0xFF33251A, 44));
				knob = GardenUI.box(704, 22, 36, 36, FlxColor.WHITE, 36);
				group.add(knob);
				value = GardenUI.text('', 580, 20, 110, 32);
			}
			else if (option.type == STRING)
			{
				group.add(GardenUI.box(530, 13, 320, 56, 0xFF4C9A4C));
				value = GardenUI.text('', 530, 22, 320, 32);
			}
			else
			{
				group.add(GardenUI.box(460, 35, 280, 12, 0xFF33251A, 12));
				knob = GardenUI.box(460, 23, 36, 36, 0xFF7BC043, 36);
				group.add(knob);
				value = GardenUI.text('', 742, 22, 135, 30);
			}
			group.add(value);
			add(group);
			var row:Row = {option: option, group: group, value: value, knob: knob};
			rows.push(row);
			refresh(row);
			group.visible = i < 5;
			group.x += 80;
			group.alpha = 0;
			FlxTween.tween(group, {x: 350, alpha: 1}, 0.3, {startDelay: Math.min(i, 5) * 0.04, ease: FlxEase.backOut});
		}
	}

	function refresh(row:Row)
	{
		var option = row.option;
		var value:Dynamic = option.getValue();
		if (option.type == BOOL)
		{
			row.value.text = value == true ? 'SI' : 'NO';
			row.knob.x = row.group.x + (value == true ? 780 : 704);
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
		row.knob.x = row.group.x + 460 + 244 * (number - min) / (max - min);
		var shown:Float = option.type == PERCENT ? Math.round(number * 100) : Math.round(number * 100) / 100;
		row.value.text = StringTools.replace(StringTools.replace(option.displayFormat, '%v', '' + shown), '%d', '' + option.defaultValue);
	}

	function slide(row:Row)
	{
		var option = row.option;
		var min:Float = option.minValue;
		var max:Float = option.maxValue;
		var step:Float = option.changeValue;
		var ratio = FlxMath.bound((FlxG.mouse.x - row.group.x - 478) / 244, 0, 1);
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
			var step = FlxG.mouse.x < row.group.x + 690 ? -1 : 1;
			option.curOption = FlxMath.wrap(option.curOption + step, 0, option.options.length - 1);
			option.setValue(option.options[option.curOption]);
			refresh(row);
		}
		option.change(); // puede cambiar de pantalla: va al final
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

	function inside(group:FlxSpriteGroup, width:Int, height:Int):Bool
		return FlxG.mouse.x > group.x && FlxG.mouse.x < group.x + width && FlxG.mouse.y > group.y && FlxG.mouse.y < group.y + height;

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		if (typed < fullText.length)
		{
			typed += elapsed * 60;
			description.text = fullText.substr(0, Std.int(typed));
		}
		if (busy || subState != null) return;

		var x = FlxG.mouse.x;
		var y = FlxG.mouse.y;

		if (controls.BACK || (FlxG.mouse.justPressed && inside(backButton, 260, 70)))
		{
			leave();
			return;
		}

		if (FlxG.mouse.justPressed)
		{
			for (i in 0...tabs.length)
				if (inside(tabs[i], 260, 62))
				{
					openCategory(i);
					return;
				}
			for (i in 0...extras.length)
				if (inside(extras[i], 370, 64))
				{
					busy = true;
					FlxG.sound.play(Paths.sound('confirmMenu'));
					if (i == 0)
					{
						WeekSelectState.useOriginal = true;
						MusicBeatState.switchState(new FreeplayState());
					}
					else MusicBeatState.switchState(new RecoveredModsState());
					return;
				}

			startX = x;
			startY = lastY = y;
			moved = sliding = false;
			touched = null;
			for (row in rows)
				if (row.group.visible && x > row.group.x && x < row.group.x + 880 && y > row.group.y && y < row.group.y + 82) touched = row;
			if (touched != null)
			{
				var option = touched.option;
				sliding = option.type != BOOL && option.type != STRING && x > touched.group.x + 440 && x < touched.group.x + 760;
				fullText = option.description;
				typed = 0;
			}
		}
		if (FlxG.mouse.pressed)
		{
			if (Math.abs(x - startX) > 15 || Math.abs(y - startY) > 15) moved = true;
			if (sliding && touched != null) slide(touched);
			else if (moved && startX > 320)
			{
				// Arrastrar para ver más ajustes
				var limit = Math.max(0, rows.length * 90 - 450);
				scroll = FlxMath.bound(scroll - (y - lastY), 0, limit);
				for (i in 0...rows.length)
				{
					var group = rows[i].group;
					group.y = 120 + i * 90 - scroll;
					group.visible = group.y > 80 && group.y < 520;
				}
			}
			lastY = y;
		}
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
