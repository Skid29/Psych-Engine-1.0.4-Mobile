package states;

import flixel.FlxBasic;
import openfl.display.Bitmap;

// Reinicio: las flechas retroceden y luego la canción se carga de nuevo sin negro
class Rewind extends FlxBasic
{
	static inline var TIME:Float = 0.9;
	static inline var DISTANCE:Float = 2500;

	var clock:Float = 0;
	var startPos:Float = 0;
	var done:Bool = false;

	public function new()
	{
		super();
		startPos = Conductor.songPosition;
	}

	override function update(elapsed:Float)
	{
		var game = PlayState.instance;
		if (done) return;
		if (clock == 0)
		{
			@:privateAccess game.canPause = false;
			if (FlxG.sound.music != null) FlxG.sound.music.pause();
			game.vocals.pause();
			game.opponentVocals.pause();
		}
		clock += elapsed;
		var p = Math.min(1, clock / TIME);
		var smooth = p * p * (3 - 2 * p);
		game.paused = true;
		Conductor.songPosition = startPos - DISTANCE * smooth;

		if (p >= 1)
		{
			done = true;
			freeze();
			substates.PauseSubState.restartSong(true);
		}
	}

	// Foto de la pantalla que tapa la recarga y se desvanece
	function freeze()
	{
		var image = FlxG.stage.window.readPixels();
		if (image == null) return;
		var shot = new Bitmap(openfl.display.BitmapData.fromImage(image));
		shot.width = FlxG.stage.stageWidth;
		shot.height = FlxG.stage.stageHeight;
		FlxG.stage.addChild(shot);
		var frames = 0;
		function step(_)
		{
			frames++;
			if (frames > 20) shot.alpha -= 0.08;
			if (shot.alpha <= 0)
			{
				shot.removeEventListener(openfl.events.Event.ENTER_FRAME, step);
				FlxG.stage.removeChild(shot);
			}
		}
		shot.addEventListener(openfl.events.Event.ENTER_FRAME, step);
	}
}
