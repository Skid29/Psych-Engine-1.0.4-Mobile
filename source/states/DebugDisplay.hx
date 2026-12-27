package states;

import openfl.display.Sprite;
import openfl.events.Event;
import openfl.system.System;
import openfl.text.TextField;
import openfl.text.TextFormat;
import flixel.FlxG;

// Contador estilo V-Slice: Off, Simple o Avanzado
class DebugDisplay extends Sprite
{
	var back:Sprite = new Sprite();
	var label:TextField = new TextField();
	var graph:Sprite = new Sprite();
	var frames:Int = 0;
	var timer:Int = 0;
	var fps:Int = 0;
	var peak:Float = 0;
	var fpsHistory:Array<Float> = [];
	var memoryHistory:Array<Float> = [];

	public function new()
	{
		super();
		addChild(back);
		label.defaultTextFormat = new TextFormat('_sans', 14, 0xFFFFFF, true);
		label.selectable = false;
		label.mouseEnabled = false;
		label.x = 6;
		label.y = 4;
		label.width = 200;
		label.height = 60;
		addChild(label);
		addChild(graph);
		mouseEnabled = false;
		mouseChildren = false;
		timer = openfl.Lib.getTimer();
		addEventListener(Event.ENTER_FRAME, step);
	}

	function step(_)
	{
		if (Main.fpsVar != null) Main.fpsVar.visible = false; // se reemplaza el contador viejo
		var mode = ClientPrefs.data.debugDisplay;
		visible = mode != 'Off';
		frames++;
		var now = openfl.Lib.getTimer();
		if (now - timer < 250) return;
		fps = Math.round(frames * 1000 / (now - timer));
		frames = 0;
		timer = now;

		var memory = Math.round(System.totalMemory / 1048576 * 10) / 10;
		peak = Math.max(peak, memory);
		fpsHistory.push(fps);
		memoryHistory.push(memory);
		if (fpsHistory.length > 40) fpsHistory.shift();
		if (memoryHistory.length > 40) memoryHistory.shift();
		if (!visible) return;

		var advanced = mode == 'Avanzado';
		label.text = 'FPS: ' + fps + '\nRAM: ' + memory + ' MB' + (advanced ? ' / ' + peak + ' MB' : '');
		graph.graphics.clear();
		if (advanced)
		{
			line(fpsHistory, ClientPrefs.data.framerate, 48, 0x55FF77);
			line(memoryHistory, Math.max(1, peak), 98, 0x55CCFF);
		}

		back.graphics.clear();
		back.graphics.beginFill(0x000000, ClientPrefs.data.debugBG / 100);
		back.graphics.drawRoundRect(0, 0, 212, advanced ? 148 : 44, 10);
		back.graphics.endFill();

		// Mismo tamaño en pantalla aunque se baje la resolución
		var size = FlxG.stage.stageHeight / 720;
		scaleX = scaleY = size;
		x = y = 6 * size;
	}

	function line(values:Array<Float>, max:Float, top:Float, color:Int)
	{
		graph.graphics.lineStyle(2, color);
		for (i in 0...values.length)
		{
			var px = 6 + i * 5;
			var py = top + 44 - Math.min(1, values[i] / max) * 44;
			if (i == 0) graph.graphics.moveTo(px, py);
			else graph.graphics.lineTo(px, py);
		}
	}
}
