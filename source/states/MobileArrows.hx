package states;

import flixel.FlxBasic;
import flixel.FlxG;

// Flechas como FNF Mobile: se tocan las flechas, no un hitbox
class MobileArrows extends FlxBasic
{
	public static var held:Array<Bool> = [false, false, false, false];

	static final PLAYER_X:Array<Float> = [240, 430, 740, 930];

	public function new()
	{
		super();
		held = [false, false, false, false];
		var game = PlayState.instance;
		var bottom = FlxG.height - 175;

		for (i in 0...game.playerStrums.length)
		{
			var strum = game.playerStrums.members[i];
			strum.setPosition(PLAYER_X[i], bottom);
			strum.downScroll = true;
			strum.scale.set(0.74, 0.74);
		}
		for (i in 0...game.opponentStrums.length)
		{
			var strum = game.opponentStrums.members[i];
			strum.setPosition(40 - ScreenFit.extra() + i * 65, 50);
			strum.downScroll = false;
			strum.scale.set(0.4, 0.4);
		}
		for (note in game.unspawnNotes)
		{
			if (!note.mustPress)
			{
				note.visible = false;
				continue;
			}
			note.scale.x = 0.74;
			if (note.isSustainNote) note.flipY = true;
			else note.scale.y = 0.74;
		}
	}

	function keepLayout(game:PlayState)
	{
		for (i in 0...game.playerStrums.length)
			fix(game.playerStrums.members[i], PLAYER_X[i], FlxG.height - 175, 0.74, true);
		for (i in 0...game.opponentStrums.length)
			fix(game.opponentStrums.members[i], 40 - ScreenFit.extra() + i * 65, 50, 0.4, false);
		for (note in game.notes.members)
		{
			if (note == null || !note.exists) continue;
			if (!note.mustPress)
			{
				note.visible = false;
				continue;
			}
			note.scale.x = 0.74;
			if (note.isSustainNote) note.flipY = true;
			else note.scale.y = 0.74;
		}
	}

	function fix(strum:objects.StrumNote, x:Float, y:Float, size:Float, down:Bool)
	{
		strum.setPosition(x, y);
		strum.downScroll = down;
		if (Math.abs(strum.scale.x - size) < 0.001) return;
		strum.scale.set(size, size);
		if (strum.animation.curAnim != null) strum.playAnim(strum.animation.curAnim.name);
	}

	override function update(elapsed:Float)
	{
		var game = PlayState.instance;
		keepLayout(game);
		if (game.hitbox != null)
		{
			game.hitbox.visible = false;
			game.hitbox.active = false;
		}

		var now = [false, false, false, false];
		if (!game.paused)
		{
			for (touch in FlxG.touches.list)
			{
				if (!touch.pressed) continue;
				var point = touch.getScreenPosition(game.camHUD);
				if (point.y < FlxG.height - 300) continue;
				for (i in 0...4)
				{
					var strum = game.playerStrums.members[i];
					if (Math.abs(point.x - (strum.x + 56)) < 95) now[i] = true;
				}
			}
		}

		for (i in 0...4)
		{
			var before = held[i];
			held[i] = now[i];
			if (now[i] && !before) @:privateAccess game.keyPressed(i);
			else if (!now[i] && before) @:privateAccess game.keyReleased(i);
		}
	}
}
