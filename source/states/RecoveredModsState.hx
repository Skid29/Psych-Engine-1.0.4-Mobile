package states;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import openfl.display.BitmapData;

private typedef ModCard = {folder:String, enabled:Bool, group:FlxSpriteGroup};

// Menú de mods: se arrastran entre Desactivados y Activados
class RecoveredModsState extends RecoveredBase
{
	var cards:Array<ModCard> = [];
	var original:String;
	var dragged:ModCard = null;
	var scrolls:Array<Float> = [0, 0];
	var scrolling:Int = -1;
	var grabX:Float = 0;
	var grabY:Float = 0;
	var lastY:Float = 0;
	var busy:Bool = false;

	override function create()
	{
		super.create();
		add(new GardenBackground());
		add(GardenUI.text('ELIGE TUS MODS', 0, 30, 1280, 56));
		add(GardenUI.box(90, 120, 520, 470, 0xBB000000));
		add(GardenUI.box(670, 120, 520, 470, 0xBB000000));
		add(GardenUI.text('DESACTIVADOS', 90, 130, 520, 34));
		add(GardenUI.text('ACTIVADOS', 670, 130, 520, 34));

		Mods.updatedOnState = false;
		var list = Mods.parseList();
		for (folder in list.all) addCard(folder, list.enabled.indexOf(folder) >= 0);
		if (cards.length == 0) add(GardenUI.text('No hay mods en carpetas', 90, 330, 1100, 36));
		original = saved();
		arrange(false);

		add(GardenUI.box(330, 620, 280, 80, 0xFFD64550));
		add(GardenUI.text('CANCELAR', 330, 640, 280, 36));
		add(GardenUI.box(670, 620, 280, 80, 0xFF4C9A4C));
		add(GardenUI.text('LISTO', 670, 640, 280, 36));
	}

	function addCard(folder:String, enabled:Bool)
	{
		var group = new FlxSpriteGroup();
		group.add(GardenUI.box(0, 0, 480, 80, 0xEE6B4A2B));
		var path = Paths.mods(folder + '/pack.png');
		var icon = new FlxSprite(8, 8);
		if (FileSystem.exists(path))
		{
			var image = BitmapData.fromFile(path);
			// pack.png puede ser animado: se usa el primer cuadro de 150x150
			icon.loadGraphic(image, true, Std.int(Math.min(150, image.width)), Std.int(Math.min(150, image.height)));
		}
		else icon.makeGraphic(64, 64, 0xFF888888);
		icon.setGraphicSize(64, 64);
		icon.updateHitbox();
		group.add(icon);
		var pack:Dynamic = Mods.getPack(folder);
		var name:String = pack != null && pack.name != null ? pack.name : folder;
		var label = GardenUI.text(name, 86, 24, 384, 28);
		label.alignment = LEFT;
		group.add(label);
		add(group);
		cards.push({folder: folder, enabled: enabled, group: group});
	}

	function side(enabled:Bool):Array<ModCard>
		return [for (card in cards) if (card.enabled == enabled) card];

	function arrange(animate:Bool)
	{
		for (column in 0...2)
		{
			var list = side(column == 1);
			for (i in 0...list.length)
			{
				var group = list[i].group;
				var x = column == 0 ? 110.0 : 690.0;
				var y = 190 + i * 92 - scrolls[column];
				group.visible = y > 140 && y < 510;
				FlxTween.cancelTweensOf(group);
				if (animate) FlxTween.tween(group, {x: x, y: y}, 0.3, {ease: FlxEase.backOut});
				else group.setPosition(x, y);
			}
		}
	}

	// El texto que se guarda en modsList.txt
	function saved():String
	{
		var text = '';
		for (card in side(true)) text += card.folder + '|1\n';
		for (card in side(false)) text += card.folder + '|0\n';
		return text;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		if (busy) return;
		var x = FlxG.mouse.x;
		var y = FlxG.mouse.y;

		if (controls.BACK || (FlxG.mouse.justPressed && y > 620 && x > 330 && x < 610))
		{
			leave();
			return;
		}
		if (FlxG.mouse.justPressed && y > 620 && x > 670 && x < 950)
		{
			apply();
			return;
		}

		if (FlxG.mouse.justPressed)
		{
			dragged = null;
			scrolling = -1;
			for (card in cards)
			{
				var g = card.group;
				if (g.visible && x > g.x && x < g.x + 480 && y > g.y && y < g.y + 80) dragged = card;
			}
			if (dragged != null)
			{
				FlxTween.cancelTweensOf(dragged.group);
				grabX = x - dragged.group.x;
				grabY = y - dragged.group.y;
				remove(dragged.group, true);
				add(dragged.group); // por encima de todo
				dragged.group.angle = 0;
				sfx('scrollMenu');
			}
			else if (y > 120 && y < 590) scrolling = x < 640 ? 0 : 1;
			lastY = y;
		}

		if (FlxG.mouse.pressed)
		{
			if (dragged != null) dragged.group.setPosition(x - grabX, y - grabY);
			else if (scrolling >= 0)
			{
				var limit = Math.max(0, side(scrolling == 1).length * 92 - 380);
				scrolls[scrolling] = FlxMath.bound(scrolls[scrolling] - (y - lastY), 0, limit);
				arrange(false);
				lastY = y;
			}
		}

		if (FlxG.mouse.justReleased && dragged != null)
		{
			var card = dragged;
			dragged = null;
			var enabled = x >= 640;
			if (enabled != card.enabled) GardenUI.leaves(this, x, y);
			card.enabled = enabled;
			// Se coloca según la altura donde se soltó (el orden importa)
			cards.remove(card);
			var list = side(enabled);
			var index = Std.int(FlxMath.bound(Math.round((y - 230 + scrolls[enabled ? 1 : 0]) / 92), 0, list.length));
			cards.insert(index < list.length ? cards.indexOf(list[index]) : cards.length, card);
			sfx('confirmMenu');
			arrange(true);
		}
	}

	function apply()
	{
		var text = saved();
		if (text == original)
		{
			leave();
			return;
		}
		busy = true;
		sfx('confirmMenu');
		File.saveContent(#if mobile StorageSystem.getDirectory() + #end 'modsList.txt', text);
		Mods.updatedOnState = false;
		Mods.parseList();
		Mods.pushGlobalMods();
		Mods.loadTopMod();

		var cover = GardenUI.box(-300, 0, 1880, 720, FlxColor.WHITE, 0);
		cover.color = GardenUI.tint();
		cover.alpha = 0;
		add(cover);
		var notice = GardenUI.text('Aplicando mods...', 0, 330, 1280, 48);
		add(notice);
		FlxTween.tween(cover, {alpha: 1}, 0.4);

		// Reinicio por dentro: sin cerrar el juego
		new FlxTimer().start(1, function(_)
		{
			if (FlxG.sound.music != null) FlxG.sound.music.stop();
			RecoveredMenuState.restarted = true;
			@:privateAccess RecoveredMenuState.sawTitle = false;
			FlxTransitionableState.skipNextTransIn = true;
			MusicBeatState.switchState(new RecoveredMenuState());
		});
	}

	function leave()
	{
		busy = true;
		sfx('cancelMenu');
		MusicBeatState.switchState(new RecoveredMenuState());
	}
}
