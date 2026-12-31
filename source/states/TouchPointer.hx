package states;

import openfl.display.Sprite;
import openfl.display.Shape;
import openfl.events.Event;
import openfl.events.TouchEvent;
import flixel.FlxG;

// Indicador táctil: un círculo sigue cada dedo y una flecha marca hacia dónde se desliza
class TouchPointer extends Sprite
{
	var dots:Map<Int, Sprite> = new Map();
	var last:Map<Int, Array<Float>> = new Map();

	public function new()
	{
		super();
		mouseEnabled = false;
		mouseChildren = false;
		FlxG.stage.addEventListener(TouchEvent.TOUCH_BEGIN, begin);
		FlxG.stage.addEventListener(TouchEvent.TOUCH_MOVE, move);
		FlxG.stage.addEventListener(TouchEvent.TOUCH_END, end);
		addEventListener(Event.ENTER_FRAME, step);
	}

	function begin(e:TouchEvent)
	{
		if (dots.exists(e.touchPointID)) removeChild(dots.get(e.touchPointID));
		var dot = new Sprite();
		var circle = new Shape();
		circle.graphics.lineStyle(3, 0xB9A6FF, 0.8);
		circle.graphics.beginFill(0x5C4BD8, 0.5);
		circle.graphics.drawCircle(0, 0, 26);
		circle.graphics.endFill();
		dot.addChild(circle);
		var arrow = new Shape();
		arrow.graphics.lineStyle(9, 0x8F7CFF, 0.9);
		arrow.graphics.moveTo(34, -24);
		arrow.graphics.lineTo(58, 0);
		arrow.graphics.lineTo(34, 24);
		arrow.visible = false;
		dot.addChild(arrow);
		dot.x = e.stageX;
		dot.y = e.stageY;
		addChild(dot);
		dots.set(e.touchPointID, dot);
		last.set(e.touchPointID, [e.stageX, e.stageY, 0]);
	}

	function move(e:TouchEvent)
	{
		var dot = dots.get(e.touchPointID);
		if (dot == null) return;
		dot.x = e.stageX;
		dot.y = e.stageY;
		var from = last.get(e.touchPointID);
		var dx = e.stageX - from[0];
		var dy = e.stageY - from[1];
		if (dx * dx + dy * dy < 144) return;
		var arrow = dot.getChildAt(1);
		arrow.visible = true;
		arrow.rotation = Math.atan2(dy, dx) * 180 / Math.PI;
		last.set(e.touchPointID, [e.stageX, e.stageY, 0.15]);
	}

	function end(e:TouchEvent)
	{
		if (last.exists(e.touchPointID)) last.remove(e.touchPointID);
	}

	function step(_)
	{
		var mode = ClientPrefs.data.touchPointer;
		var playing = Std.isOfType(FlxG.state, PlayState) && FlxG.state.subState == null;
		visible = mode == 'Siempre' || (mode == 'Menus' && !playing);
		if (parent != null) parent.setChildIndex(this, parent.numChildren - 1);
		var size = FlxG.stage.stageHeight / 720;

		for (id in [for (key in dots.keys()) key])
		{
			var dot = dots.get(id);
			var info = last.get(id);
			dot.scaleX = dot.scaleY = size * 0.65;
			if (info == null)
			{
				// Ya se soltó: se desvanece
				dot.alpha -= 0.1;
				if (dot.alpha <= 0)
				{
					removeChild(dot);
					dots.remove(id);
				}
			}
			else if (info[2] > 0)
			{
				info[2] -= FlxG.elapsed;
				if (info[2] <= 0) dot.getChildAt(1).visible = false;
			}
		}
	}
}
