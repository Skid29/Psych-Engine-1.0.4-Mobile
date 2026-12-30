package states;

import openfl.display.Sprite;
import openfl.display.Shape;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.events.Event;
import openfl.events.TouchEvent;
import openfl.text.TextField;
import openfl.text.TextFormat;
import flixel.FlxG;

// Franja de desbloqueo con foto grande y confeti. Se toca para cerrarla
class Notice extends Sprite
{
	static var queue:Array<Array<String>> = []; // título, nombre, foto
	static var showing:Bool = false;

	public static function unlock(song:String)
	{
		switch (song)
		{
			case 'childs-play':
				queue.push(['Desbloqueaste el final', 'Crack', 'Crack']);
				queue.push(['Desbloqueaste el final', 'Fire Overheat', 'Fire']);
			case 'suffering-siblings':
				for (name in ['Max', 'Dashy', 'Waty']) queue.push(['Desbloqueaste el final', name, name]);
			case 'come-along-with-fire':
				queue.push(['Desbloqueaste el final', 'Fire Very-Hot', 'fireveryhot']);
				queue.push(['Desbloqueaste el final', 'Derick', 'Derick']);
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
	var leaving:Float = -1;
	var last:Int;
	var band:Sprite = new Sprite();
	var photoBox:Sprite = new Sprite();
	var words:Sprite = new Sprite();
	var confetti:Array<Shape> = [];

	public function new(title:String, name:String, photo:String)
	{
		super();
		addChild(band);
		band.graphics.beginFill(0x1E0B33, 0.94);
		band.graphics.drawRect(-200, 0, 1680, 250);
		band.graphics.beginFill(0xFFD54A);
		band.graphics.drawRect(-200, 0, 1680, 10);
		band.graphics.drawRect(-200, 240, 1680, 10);
		band.graphics.endFill();
		band.y = 235;

		var path = photo == '' ? '' : Paths.modFolders('images/perfil/' + photo + '.png');
		photoBox.graphics.beginFill(0xFFD54A);
		photoBox.graphics.drawCircle(0, 0, 145);
		photoBox.graphics.beginFill(0xFFF3E3);
		photoBox.graphics.drawCircle(0, 0, 133);
		photoBox.graphics.endFill();
		if (path != '' && FileSystem.exists(path))
		{
			var image = new Bitmap(BitmapData.fromFile(path));
			image.smoothing = true;
			image.scaleX = image.scaleY = 220 / Math.max(image.bitmapData.width, image.bitmapData.height);
			image.x = -image.width / 2;
			image.y = -image.height / 2;
			photoBox.addChild(image);
		}
		else line(photoBox, '?', -70, -90, 140, 130, 0x2E1245);
		photoBox.x = 270;
		photoBox.y = 360;
		addChild(photoBox);

		line(words, title.toUpperCase(), 450, 285, 750, 42, 0xFFD54A);
		line(words, name, 450, 345, 750, 70, 0xFFFFFF);
		line(words, 'Toca para cerrar', 450, 440, 750, 24, 0xB9A6FF);
		addChild(words);

		for (i in 0...60)
		{
			var piece = new Shape();
			piece.graphics.beginFill([0xFFD54A, 0xFF5C8A, 0x5CE1FF, 0x7BE04A][i % 4]);
			piece.graphics.drawRect(-6, -3, 12, 6);
			piece.graphics.endFill();
			piece.x = FlxG.random.int(0, 1280);
			piece.y = FlxG.random.int(-500, 0);
			addChild(piece);
			confetti.push(piece);
		}

		addEventListener(TouchEvent.TOUCH_BEGIN, function(e)
		{
			e.stopPropagation();
			if (leaving < 0 && clock > 0.5) leaving = 0;
		});
		last = openfl.Lib.getTimer();
		FlxG.sound.play(Paths.sound('confirmMenu'));
		addEventListener(Event.ENTER_FRAME, step);
	}

	function line(parent:Sprite, value:String, x:Float, y:Float, width:Float, size:Int, color:Int)
	{
		var text = new TextField();
		text.defaultTextFormat = new TextFormat('_sans', size, color, true);
		text.selectable = false;
		text.mouseEnabled = false;
		text.x = x;
		text.y = y;
		text.width = width;
		text.height = size * 1.4;
		text.text = value;
		parent.addChild(text);
	}

	// Entrada con rebote (0 a 1)
	static function back(t:Float):Float
	{
		t = Math.max(0, Math.min(1, t)) - 1;
		return 1 + 2.7 * t * t * t + 1.7 * t * t;
	}

	function step(_)
	{
		var now = openfl.Lib.getTimer();
		var delta = Math.min(0.05, (now - last) / 1000);
		clock += delta;
		last = now;
		x = FlxG.game.x;
		y = FlxG.game.y;
		scaleX = FlxG.scaleMode.scale.x;
		scaleY = FlxG.scaleMode.scale.y;

		band.scaleX = 1;
		band.x = -1500 * (1 - back(clock / 0.35));
		var pop = back((clock - 0.2) / 0.4);
		photoBox.scaleX = photoBox.scaleY = Math.max(0, pop) * (1 + Math.sin(clock * 5) * 0.02);
		words.x = 900 * (1 - back((clock - 0.3) / 0.4));
		for (i in 0...confetti.length)
		{
			confetti[i].y += (180 + i % 5 * 45) * delta;
			confetti[i].rotation += (i % 2 == 0 ? 260 : -260) * delta;
			confetti[i].visible = confetti[i].y < 720;
		}

		if (leaving < 0 && clock > 4.5) leaving = 0;
		if (leaving < 0) return;
		leaving += delta;
		alpha = 1 - leaving / 0.3;
		if (leaving < 0.3) return;
		removeEventListener(Event.ENTER_FRAME, step);
		parent.removeChild(this);
		if (queue.length > 0) next(0.2);
		else showing = false;
	}
}
