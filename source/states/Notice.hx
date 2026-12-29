package states;

import openfl.display.Sprite;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.events.Event;
import openfl.text.TextField;
import openfl.text.TextFormat;
import flixel.FlxG;

// Aviso de desbloqueo en la esquina (sigue aunque cambie la pantalla)
class Notice extends Sprite
{
	static var queue:Array<Array<String>> = []; // título, detalle, foto
	static var showing:Bool = false;

	public static function unlock(song:String)
	{
		switch (song)
		{
			case 'childs-play':
				queue.push(['Nuevo final', 'Crack', 'Crack']);
				queue.push(['Nuevo final', 'Fire Overheat', 'Fire']);
			case 'suffering-siblings':
				for (name in ['Max', 'Dashy', 'Waty']) queue.push(['Nuevo final', name, name]);
			case 'come-along-with-fire':
				queue.push(['Nuevo final', 'Fire Very-Hot', 'fireveryhot']);
				queue.push(['Nuevo final', 'Derick', 'Derick']);
			default:
				var track = SongBook.find(song);
				if (track != null && track.secret) queue.push(['Secreto revelado', track.name, '']);
		}
		if (!showing && queue.length > 0) next(2.5); // después de los stickers
	}

	static function next(delay:Float)
	{
		showing = true;
		haxe.Timer.delay(function()
		{
			var data = queue.shift();
			FlxG.stage.addChild(new Notice(data[0], data[1], data[2]));
		}, Std.int(delay * 1000));
	}

	var clock:Float = 0;
	var last:Int;

	public function new(title:String, detail:String, photo:String)
	{
		super();
		graphics.lineStyle(5, 0xFFD54A);
		graphics.beginFill(0x2E1245, 0.95);
		graphics.drawRoundRect(0, 0, 430, 120, 30);
		graphics.endFill();
		var path = photo == '' ? '' : Paths.modFolders('images/perfil/' + photo + '.png');
		if (path != '' && FileSystem.exists(path))
		{
			var image = new Bitmap(BitmapData.fromFile(path));
			image.smoothing = true;
			image.scaleX = image.scaleY = 100 / Math.max(image.bitmapData.width, image.bitmapData.height);
			image.x = 12;
			image.y = 10;
			addChild(image);
		}
		line(title.toUpperCase(), 18, 22, 0xFFD54A);
		line(detail, 58, 34, 0xFFFFFF);
		last = openfl.Lib.getTimer();
		FlxG.sound.play(Paths.sound('confirmMenu'));
		addEventListener(Event.ENTER_FRAME, step);
	}

	function line(value:String, y:Float, size:Int, color:Int)
	{
		var text = new TextField();
		text.defaultTextFormat = new TextFormat('_sans', size, color, true);
		text.selectable = false;
		text.x = 125;
		text.y = y;
		text.width = 300;
		text.height = 50;
		text.text = value;
		addChild(text);
	}

	function step(_)
	{
		var now = openfl.Lib.getTimer();
		clock += Math.min(0.05, (now - last) / 1000);
		last = now;
		var size = FlxG.stage.stageHeight / 720;
		scaleX = scaleY = size;
		// Entra con rebote, espera y se va
		var enter = Math.min(1, clock / 0.45);
		var bounce = 1 + 2.2 * Math.pow(enter - 1, 3) + 1.2 * Math.pow(enter - 1, 2);
		var exit = Math.max(0, clock - 3) / 0.35;
		x = FlxG.stage.stageWidth - 455 * size * bounce + exit * 500 * size;
		y = 20 * size;
		if (parent != null) parent.setChildIndex(this, parent.numChildren - 1);
		if (clock < 3.4) return;
		removeEventListener(Event.ENTER_FRAME, step);
		parent.removeChild(this);
		if (queue.length > 0) next(0.2);
		else showing = false;
	}
}
