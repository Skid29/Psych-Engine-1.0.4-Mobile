package states;

import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxSpriteUtil;

// Piezas con estilo de jardín que usan las opciones y el menú de mods
class GardenUI
{
	// Fuente propia (fonts/options.ttf); si no está, usa la del motor
	public static function font():String
	{
		var path = Paths.font('options.ttf');
		return FileSystem.exists(path) ? path : Paths.font('vcr.ttf');
	}

	public static function box(x:Float, y:Float, width:Int, height:Int, color:FlxColor, radius:Int = 30):FlxSprite
	{
		var s = new FlxSprite(x, y).makeGraphic(width, height, FlxColor.TRANSPARENT, false, 'box_${width}_${height}_${color}_$radius');
		FlxSpriteUtil.drawRoundRect(s, 0, 0, width, height, radius, radius, color);
		return s;
	}

	public static function text(value:String, x:Float, y:Float, width:Float, size:Int):FlxText
	{
		var t = new FlxText(x, y, width, value, size);
		t.setFormat(font(), size, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		t.borderSize = 3;
		return t;
	}

	public static function cloud(x:Float, y:Float):FlxSprite
	{
		var fill = tint();
		var edge:FlxColor = fill.getLightened(0.55);
		var s = new FlxSprite(x, y).makeGraphic(340, 170, FlxColor.TRANSPARENT, false, 'gardenCloud_$fill');
		// Primero el borde (un poco más grande) y encima el color
		for (pass in 0...2)
		{
			var extra = pass == 0 ? 7 : 0;
			var color = pass == 0 ? edge : fill;
			for (c in [[75, 105, 56], [150, 80, 72], [235, 94, 66], [278, 118, 50]])
				FlxSpriteUtil.drawCircle(s, c[0], c[1], c[2] + extra, color);
			FlxSpriteUtil.drawRoundRect(s, 26 - extra, 105 - extra, 288 + extra * 2, 58 + extra * 2, 58, 58, color);
		}
		return s;
	}

	// Color de la nube de transición según la hora
	public static function tint():FlxColor
	{
		var hour = Date.now().getHours();
		if (hour >= 19) return 0xFF5C1797;
		if (hour < 6) return 0xFF2E0D4C;
		return 0xFFFC9681;
	}

	// Hojitas al tocar algo
	public static function leaves(state:flixel.FlxState, x:Float, y:Float)
	{
		for (i in 0...8)
		{
			var leaf = box(x, y, 18, 10, 0xFF7BC043, 10);
			leaf.angle = FlxG.random.int(0, 360);
			state.add(leaf);
			FlxTween.tween(leaf, {x: x + FlxG.random.int(-90, 90), y: y + FlxG.random.int(-60, 80), angle: leaf.angle + 180, alpha: 0}, 0.5,
				{ease: FlxEase.quadOut, onComplete: function(_)
				{
					state.remove(leaf, true);
					leaf.destroy();
				}});
		}
	}
}
