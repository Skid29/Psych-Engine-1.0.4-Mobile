package states;

import backend.Highscore;
import backend.Difficulty;

typedef Track = {id:String, name:String, bg:Int, icon:String, color:Int, font:String, music:String, diff:String, secret:Bool}

// Todas las canciones del mod en un solo lugar
class SongBook
{
	// bg: 0 atardecer, 1 noche, 2 lluvia
	public static final WEEKS:Array<{name:String, tracks:Array<Track>}> = [
		{name: 'Week One', tracks: [
			{id: 'childs-play', name: 'Childs Play', bg: 1, icon: 'crack', color: 0xFFAF66CE, font: 'Loading.ttf', music: 'crack', diff: 'Normal', secret: false},
			{id: 'suffering-siblings', name: 'Suffering Siblings', bg: 2, icon: 'max', color: 0xFF6BAA3C, font: 'dash.ttf', music: 'max', diff: 'Normal', secret: false}
		]},
		{name: 'Week Alternativo', tracks: [
			{id: 'come-along-with-fire', name: 'Come Along With Fire', bg: 0, icon: 'god', color: 0xFFE8641E, font: 'Loading.ttf', music: 'firegod', diff: 'God', secret: false}
		]},
		{name: 'Extras', tracks: [
			{id: 'humiliation', name: 'Humiliation', bg: 1, icon: 'deprifire', color: 0xFF4A6FD0, font: 'Loading.ttf', music: 'fire', diff: 'Normal', secret: true},
			{id: 'su-vecindad', name: 'Su Vecindad', bg: 0, icon: 'isma', color: 0xFFD0A04A, font: 'Loading.ttf', music: 'Isma', diff: 'Normal', secret: true}
		]}
	];

	public static function find(id:String):Track
	{
		for (week in WEEKS)
			for (track in week.tracks)
				if (track.id == id) return track;
		return null;
	}

	// Puntos con la dificultad propia de cada canción
	public static function score(id:String):Int
	{
		var track = find(id);
		if (track == null) return 0;
		var old = Difficulty.list;
		Difficulty.list = [track.diff];
		var value = Highscore.getScore(id, 0);
		Difficulty.list = old;
		return value;
	}

	public static function rating(id:String):Float
	{
		var track = find(id);
		var old = Difficulty.list;
		Difficulty.list = [track.diff];
		var value = Highscore.getRating(id, 0);
		Difficulty.list = old;
		return value;
	}

	public static function passed(id:String):Bool
		return score(id) > 0;

	public static function hidden(id:String):Bool
	{
		var track = find(id);
		return track != null && track.secret && !passed(id);
	}

	public static function isNew(id:String):Bool
	{
		var played:Array<String> = FlxG.save.data.played;
		return hidden(id) && (played == null || played.indexOf(id) < 0);
	}

	public static function markPlayed(id:String)
	{
		var played:Array<String> = FlxG.save.data.played == null ? [] : FlxG.save.data.played;
		if (played.indexOf(id) >= 0) return;
		played.push(id);
		FlxG.save.data.played = played;
		FlxG.save.flush();
	}

	// Letras al azar del mismo largo que el nombre
	public static function scramble(name:String):String
	{
		var letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
		var result = '';
		for (i in 0...name.length)
			result += name.charAt(i) == ' ' ? ' ' : letters.charAt(FlxG.random.int(0, 25));
		return result;
	}
}
