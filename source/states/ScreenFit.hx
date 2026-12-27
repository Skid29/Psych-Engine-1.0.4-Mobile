package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxBasic;
import flixel.graphics.FlxGraphic;

// Pantalla completa real: las cámaras muestran más a los lados, sin estirar
class ScreenFit
{
	static var hooked:Bool = false;
	static var changed:Bool = false;

	public static function apply()
	{
		if (hooked) return;
		hooked = true;
		FlxG.signals.preDraw.add(update);
		FlxG.signals.postDraw.add(effects);
		FlxG.stage.addChild(new DebugDisplay());
		// La resolución se aplica cuando la ventana ya está lista
		haxe.Timer.delay(RenderQuality.apply, 500);
	}

	static function update()
	{
		var on = ClientPrefs.data.fullScreenStretch;
		if (!on && !changed) return;
		for (cam in FlxG.cameras.list)
		{
			var size = on ? 2 : 1;
			cam.flashSprite.scaleX = cam.flashSprite.scaleY = size;
			cam.setScale(cam.zoom / size, cam.zoom / size);
		}
		changed = on;

		// Las capas oscuras o de color de pantalla completa también se ensanchan
		if (!on || FlxG.state == null) return;
		widen(FlxG.state.members);
		if (FlxG.state.subState != null) widen(FlxG.state.subState.members);
	}

	static var solid:Map<FlxGraphic, Bool> = new Map();

	static function widen(members:Array<FlxBasic>)
	{
		var inGame = Std.isOfType(FlxG.state, PlayState);
		for (basic in members)
		{
			if (!Std.isOfType(basic, FlxSprite)) continue;
			var s:FlxSprite = cast basic;
			if (s.graphic == null) continue;
			var width = s.frameWidth * Math.abs(s.scale.x);
			var height = s.frameHeight * Math.abs(s.scale.y);
			// Solo lo que mide justo una pantalla y está centrado
			if (width < 1270 || width > 1400 || height < 700) continue;
			var center = s.x - s.offset.x + s.frameWidth / 2;
			if (Math.abs(center - 640) > 130) continue;
			var hud = inGame && s.cameras != null && s.cameras[0] != FlxG.camera;
			if (hud || isSolid(s.graphic)) s.scale.x *= (1280 * wide() + 4) / width;
		}
	}

	// ¿Es un cuadro de un solo color?
	static function isSolid(graphic:FlxGraphic):Bool
	{
		var known = solid.get(graphic);
		if (known != null) return known;
		var result = false;
		var bitmap = graphic.bitmap;
		if (bitmap != null && bitmap.readable)
		{
			var color = bitmap.getPixel32(1, 1);
			result = bitmap.getPixel32(bitmap.width >> 1, bitmap.height >> 1) == color
				&& bitmap.getPixel32(bitmap.width - 2, bitmap.height - 2) == color
				&& bitmap.getPixel32(bitmap.width >> 2, bitmap.height >> 1) == color;
		}
		solid.set(graphic, result);
		return result;
	}

	// Los fundidos y destellos de la cámara también cubren los lados
	static function effects()
	{
		if (!ClientPrefs.data.fullScreenStretch) return;
		for (cam in FlxG.cameras.list)
		{
			@:privateAccess
			{
				if (cam._fxFlashAlpha > 0) sides(cam, cam._fxFlashColor, cam._fxFlashAlpha);
				if (cam._fxFadeAlpha > 0) sides(cam, cam._fxFadeColor, cam._fxFadeAlpha);
			}
		}
	}

	static function sides(cam:flixel.FlxCamera, color:flixel.util.FlxColor, alpha:Float)
	{
		var graphics = @:privateAccess cam.canvas.graphics;
		graphics.beginFill(color & 0x00ffffff, alpha * (color.alpha == 0 ? 1 : color.alphaFloat));
		graphics.drawRect(-1000, -200, 999, cam.height + 400);
		graphics.drawRect(cam.width + 1, -200, 999, cam.height + 400);
		graphics.endFill();
	}

	// Cuánto se ve de más a cada lado (en píxeles del juego)
	public static function extra():Float
	{
		if (!ClientPrefs.data.fullScreenStretch) return 0;
		return Math.max(0, (FlxG.stage.stageWidth / FlxG.scaleMode.scale.x - 1280) / 2);
	}

	public static function wide():Float
		return (1280 + extra() * 2) / 1280;
}
