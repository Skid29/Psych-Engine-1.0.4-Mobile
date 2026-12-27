package states.editors;

import openfl.display.Sprite;
import openfl.events.Event;
import openfl.events.TouchEvent;
import openfl.events.KeyboardEvent;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.text.TextFormatAlign;
import flixel.FlxG;

// Botones táctiles que hacen de teclado en el editor de charts
class EditorPad extends Sprite
{
	var panel:Sprite = new Sprite();
	var held:Map<Int, Bool> = new Map();
	var owner:flixel.FlxState;

	public function new()
	{
		super();
		owner = FlxG.state;
		addChild(panel);
		// texto, tecla, columna, fila
		var keys:Array<Array<Dynamic>> = [
			['SUBIR', 87, 0, 0], ['BAJAR', 83, 0, 1], ['SEC -', 65, 1, 0], ['SEC +', 68, 1, 1],
			['NOTA -', 81, 2, 0], ['NOTA +', 69, 2, 1], ['ZOOM -', 90, 3, 0], ['ZOOM +', 88, 3, 1],
			['SNAP -', 37, 4, 0], ['SNAP +', 39, 4, 1], ['PLAY', 32, 5, 0], ['PROBAR', 13, 5, 1],
			['BORRAR', 46, 6, 0], ['INICIO', 82, 6, 1], ['SHIFT', 16, 7, 0], ['CTRL', 17, 7, 1],
			['ESC', 27, 8, 0]
		];
		for (k in keys) button(panel, k[0], 5 + k[2] * 141, 560 + k[3] * 78, k[1]);
		button(this, 'TECLAS', 5, 480, 0);
		addEventListener(Event.ENTER_FRAME, follow);
	}

	function button(parent:Sprite, name:String, px:Float, py:Float, code:Int)
	{
		var b = new Sprite();
		function paint(color:Int)
		{
			b.graphics.clear();
			b.graphics.beginFill(color, 0.65);
			b.graphics.drawRoundRect(0, 0, 134, 70, 18);
		}
		paint(0x222244);
		var t = new TextField();
		var format = new TextFormat('_sans', 24, 0xFFFFFF, true);
		format.align = TextFormatAlign.CENTER;
		t.defaultTextFormat = format;
		t.width = 134;
		t.height = 36;
		t.y = 20;
		t.text = name;
		t.mouseEnabled = false;
		b.addChild(t);
		b.x = px;
		b.y = py;
		var sticky = code == 16 || code == 17; // SHIFT y CTRL se quedan puestos
		b.addEventListener(TouchEvent.TOUCH_BEGIN, function(e)
		{
			e.stopPropagation();
			if (code == 0) panel.visible = !panel.visible;
			else if (sticky && held.exists(code))
			{
				send(code, false);
				paint(0x222244);
			}
			else
			{
				send(code, true);
				paint(0x8844CC);
			}
		});
		function release(e:TouchEvent)
		{
			e.stopPropagation();
			if (code != 0 && !sticky && held.exists(code))
			{
				send(code, false);
				paint(0x222244);
			}
		}
		b.addEventListener(TouchEvent.TOUCH_END, release);
		b.addEventListener(TouchEvent.TOUCH_OUT, release);
		parent.addChild(b);
	}

	function send(code:Int, down:Bool)
	{
		if (down) held.set(code, true);
		else held.remove(code);
		FlxG.stage.dispatchEvent(new KeyboardEvent(down ? KeyboardEvent.KEY_DOWN : KeyboardEvent.KEY_UP, true, false, 0, code));
	}

	function follow(_)
	{
		// Se quita solo al salir del editor
		if (FlxG.state != owner)
		{
			for (code in [for (c in held.keys()) c]) send(code, false);
			removeEventListener(Event.ENTER_FRAME, follow);
			FlxG.stage.removeChild(this);
			return;
		}
		x = FlxG.game.x;
		y = FlxG.game.y;
		scaleX = FlxG.scaleMode.scale.x;
		scaleY = FlxG.scaleMode.scale.y;
	}
}
