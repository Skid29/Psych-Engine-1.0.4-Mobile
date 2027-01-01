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
		FlxG.signals.postUpdate.add(cameras);
		FlxG.signals.postDraw.add(effects);
		FlxG.stage.addChild(shade);
		FlxG.stage.addChild(new DebugDisplay());
		FlxG.stage.addChild(new TouchPointer());
		// La resolución se aplica cuando la ventana ya está lista
		haxe.Timer.delay(RenderQuality.apply, 500);
	}

	static function cameras()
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
	}

	static function update()
	{
		cameras();
		var on = ClientPrefs.data.fullScreenStretch;

		// Las capas oscuras o de color de pantalla completa también se ensanchan
		if (!on || FlxG.state == null) return;
		// No hace falta revisar en cada cuadro
		if (++tick < 6) return;
		tick = 0;
		widen(FlxG.state.members);
		if (FlxG.state.subState != null) widen(FlxG.state.subState.members);
	}

	static var solid:Map<FlxGraphic, Bool> = new Map();
	static var tick:Int = 0;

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
			if (width < 1270 || width > 2000 || height < 20) continue;
			// Solo lo que va de lado a lado de la pantalla y no llega a los bordes nuevos
			var center = s.x - s.offset.x + s.frameWidth / 2;
			var left = center - width / 2;
			var right = center + width / 2;
			if (left > 10 || right < 1270) continue;
			if (left <= -extra() + 1 && right >= 1280 + extra() - 1) continue;

			var hud = inGame && s.cameras != null && s.cameras[0] != FlxG.camera;
			// En el escenario solo las capas grandes; en el HUD también las franjas
			if (!hud && height < 700) continue;
			if ((hud && height >= 700 && width <= 1290) || isSolid(s.graphic))
			{
				var half = Math.max(center + extra(), 1280 + extra() - center) + 2;
				s.scale.x *= half * 2 / width;
			}
		}
	}

	// ¿Es un cuadro de un solo color?
	static function isSolid(graphic:FlxGraphic):Bool
	{
		var known = solid.get(graphic);
		if (known != null) return known;
		var result = false;
		var bitmap = graphic.bitmap;
		// Las imágenes guardadas en la GPU no se pueden leer: nunca son cuadros lisos
		var readable = false;
		@:privateAccess
		{
			readable = bitmap != null && bitmap.readable && bitmap.image != null && bitmap.image.buffer != null
				&& bitmap.image.buffer.data != null;
		}
		if (readable)
		{
			try
			{
				var w = bitmap.width;
				var h = bitmap.height;
				var color = bitmap.getPixel32(0, 0);
				// Transparente en las esquinas = dibujo (logo, botones), no un cuadro
				result = (color >>> 24) != 0
					&& bitmap.getPixel32(w >> 1, h >> 1) == color
					&& bitmap.getPixel32(w - 1, h - 1) == color
					&& bitmap.getPixel32(w >> 2, h >> 1) == color;
			}
			catch (e:Dynamic) result = false;
		}
		solid.set(graphic, result);
		return result;
	}

	// Los fundidos y destellos también cubren los lados: se pintan por encima
	static var shade:openfl.display.Shape = new openfl.display.Shape();

	static function effects()
	{
		var graphics = shade.graphics;
		graphics.clear();
		// Solo en canciones: en los menús tapaba los lados de negro
		if (!ClientPrefs.data.fullScreenStretch || !Std.isOfType(FlxG.state, PlayState)) return;

		var color:Int = 0;
		var alpha:Float = 0;
		for (cam in FlxG.cameras.list)
		{
			@:privateAccess
			{
				if (cam._fxFlashAlpha > alpha) { alpha = cam._fxFlashAlpha; color = cam._fxFlashColor; }
				if (cam._fxFadeAlpha > alpha) { alpha = cam._fxFadeAlpha; color = cam._fxFadeColor; }
			}
		}
		if (alpha <= 0) return;

		var left = FlxG.game.x;
		var right = left + 1280 * FlxG.scaleMode.scale.x;
		var height = FlxG.stage.stageHeight;
		graphics.beginFill(color & 0xffffff, Math.min(1, alpha));
		graphics.drawRect(0, 0, left, height);
		graphics.drawRect(right, 0, FlxG.stage.stageWidth - right, height);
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
