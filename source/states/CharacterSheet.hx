package states;

import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxRect;
import flixel.util.FlxSpriteUtil;
import openfl.utils.AssetType;
import backend.Highscore;

private typedef Sheet = {title:String, image:String, song:String, songName:String, text:String, ending:String};

// Ficha de un personaje: historia y final (se desbloquea al pasar su canción)
class CharacterSheet extends FlxSpriteGroup
{
	static inline var TOP:Float = 190;
	static inline var VIEW:Float = 390;

	public var closed:Bool = false;

	var key:String;
	var body:FlxText;
	var bar:FlxSprite;
	var scroll:Float = 0;
	var lastY:Float = 0;
	var dragging:Bool = false;
	var variant:FlxSprite; // flecha entre los dos Fire

	static function data(key:String):Sheet
	{
		return switch (key)
		{
			case 'Crack': {title: 'CRACK', image: 'Crack', song: 'childs-play', songName: 'Childs Play',
				text: 'Crack era un gato muy pícaro y travieso que disfrutaba de su vida junto a sus amigos. Sin embargo todo cambió cuando su mundo comenzó a ser infectado por The Glitch, una corrupción proveniente del universo de Learning with Pibby. Al ver cómo su mundo era consumido Crack se sintió perdido y solo quería proteger a sus amigos, pero no tuvo la suerte de sobrevivir y terminó siendo absorbido por el Glitch. Ahora completamente corrupto aparenta ser un gato llorón, triste e indefenso, aunque esa actitud es solamente una fachada que oculta su verdadera personalidad.',
				ending: 'Termina siendo descubierto por Fire Overheat quien al enterarse de que estaba corrupto actúa por venganza y lo quema completamente hasta dejarlo sin rastro.'};
			case 'Fire': {title: 'FIRE-OVERHEAT', image: 'Fire', song: 'childs-play', songName: 'Childs Play',
				text: 'Fire Overheat es una variante de Fire Very-Hot proveniente de un mundo alternativo. A diferencia del original posee órganos internos formados por materia y energía ígnea, lo que lo convierte en un ser mortal. Tiene una personalidad bastante confiada, impulsiva y vengativa, por lo que no suele dejar pasar las cosas que considera una ofensa. Durante la infección de The Glitch consiguió sobrevivir y terminó encontrándose con Crack, quien ocultaba su verdadera naturaleza.',
				ending: 'Al descubrir que estaba corrupto decidió acabar con él utilizando sus llamas, pero aquello lo dejó sin energía y vulnerable ante Max, quien aprovechó la oportunidad para infectarlo. Desde entonces Fire Overheat se convirtió en una nueva amenaza para los supervivientes.'};
			case 'Max': {title: 'MAX', image: 'Max', song: 'suffering-siblings', songName: 'Suffering Siblings',
				text: 'Max era un chico genial con una personalidad despreocupada y un estilo bastante cool. Sin embargo terminó siendo infectado por The Glitch sin conocer exactamente el motivo. A pesar de estar corrupto logró hacerse pasar por una persona completamente normal y continuó comportándose como el amigo de Crack. Lo que Crack no sabía era que Max ya estaba infectado, y al confiar en él terminó bajando la guardia y siendo víctima de la corrupción también.',
				ending: 'Max al toparse con Dashy y Waty le dieron su fin con el arma de Dashy.'};
			case 'Dashy': {title: 'DASHY', image: 'Dashy', song: 'suffering-siblings', songName: 'Suffering Siblings',
				text: 'Dashy es un chico bastante confiado, atrevido y decidido, con una actitud despreocupada y un estilo muy cool. Tiene una personalidad valiente y no es de los que se rinden fácilmente. Cuando The Glitch comenzó a consumir su mundo decidió defenderse y no dejarse atrapar, utilizando un arma para mantener la corrupción alejada. Durante su supervivencia estuvo acompañado de su novia, pero lamentablemente ella no tuvo la misma suerte y terminó siendo infectada. Ahora Dashy continúa sobreviviendo por su cuenta, decidido a no dejarse vencer por The Glitch.',
				ending: 'Después de enfrentarse a Max y Fire para proteger a Waty consigue ayudar a derrotar a Max pero termina quedándose sin munición. Por eso decide escapar junto a Waty en lugar de enfrentarse nuevamente a Fire.'};
			case 'Waty': {title: 'WATY', image: 'Waty', song: 'suffering-siblings', songName: 'Suffering Siblings',
				text: 'Waty es una chica de agua, novia de Fire Overheat. Tiene una personalidad alegre, juguetona y bastante confiada. Suele mostrarse tranquila, simpática y con una actitud algo presumida. Cuando The Glitch comenzó a infectar su mundo logró mantenerse con vida y continuar escapando de la corrupción. Durante su camino terminó encontrándose con Dashy, quien se convirtió en un compañero importante para su supervivencia. Actualmente Waty sigue luchando por mantenerse a salvo junto a él.',
				ending: 'Al descubrir que su novio Fire ha sido infectado pasa por un momento difícil, pero termina aceptando la situación y lucha por sobrevivir. Finalmente consigue escapar junto a Dashy.'};
			case 'VeryHot': {title: 'FIRE VERY-HOT', image: 'fireveryhot', song: 'come-along-with-fire', songName: 'Come Along With Fire',
				text: 'Una criatura hecha completamente de fuego que ya se encuentra infectada por The Glitch. Se caracteriza por su actitud tranquila y relajada, aunque utiliza esa personalidad para esconder su verdadera naturaleza. No tiene órganos y no puede morir como un ser vivo convencional.',
				ending: 'Ya estaba infectado desde antes de encontrarse con Derick. Al revelar su verdadera naturaleza obliga a Derick a enfrentarse a él, pero Derick no consigue sobrevivir al encuentro.'};
			default: {title: 'DERICK', image: 'Derick', song: 'come-along-with-fire', songName: 'Come Along With Fire',
				text: 'Un personaje que existe exclusivamente en el mundo de Fire Very-Hot. Es alguien que lleva una vida aparentemente normal y mantiene una relación de confianza con Fire, sin sospechar lo que realmente ocurre.',
				ending: 'No consigue sobrevivir al enfrentamiento contra Fire Very-Hot después de descubrir que estaba infectado.'};
		}
	}

	// La fuente propia no lleva acentos, comas ni puntos: cada frase va en su línea
	static function clean(value:String):String
	{
		var from = ['á', 'é', 'í', 'ó', 'ú', 'ñ', ','];
		var to = ['a', 'e', 'i', 'o', 'u', 'n', ''];
		for (i in 0...from.length) value = StringTools.replace(value, from[i], to[i]);
		value = StringTools.replace(value, '. ', '\n\n');
		return StringTools.replace(value, '.', '');
	}

	// Flecha gris como la del diseño
	public static function arrow(x:Float, y:Float, width:Int, height:Int, left:Bool):FlxSprite
	{
		var s = new FlxSprite(x, y).makeGraphic(width, height, FlxColor.TRANSPARENT, false, 'arrow_${width}_${height}_$left');
		var tip:Float = left ? 6 : width - 6;
		var back:Float = left ? width - 6 : 6;
		var points = [flixel.math.FlxPoint.get(tip, height / 2), flixel.math.FlxPoint.get(back, 6), flixel.math.FlxPoint.get(back, height - 6)];
		FlxSpriteUtil.drawPolygon(s, points, 0xFF9391AE, {thickness: 10, color: FlxColor.BLACK, jointStyle: openfl.display.JointStyle.ROUND});
		return s;
	}

	public function new(key:String)
	{
		super();
		add(GardenUI.box(-300, 0, 1880, 720, 0xAA000000, 0));
		add(GardenUI.box(232, 82, 816, 556, 0xFF82757A));
		add(GardenUI.box(240, 90, 800, 540, 0xFFBB9679));
		build(key);
	}

	function build(value:String)
	{
		// Quita lo de la ficha anterior (se quedan el fondo y el marco)
		while (members.length > 3)
		{
			var old = members[members.length - 1];
			remove(old, true);
			old.destroy();
		}
		key = value;
		scroll = 0;
		var sheet = data(key);

		var title = GardenUI.text(sheet.title, 250, 108, 780, 52);
		title.color = 0xFFFFD6D6;
		add(title);

		var story = clean(sheet.text);
		if (Highscore.getScore(sheet.song, 0) > 0) story += '\n\nFINAL\n\n' + clean(sheet.ending);
		else story += '\n\nFINAL BLOQUEADO\nPasa ' + sheet.songName;
		body = new FlxText(270, TOP, 500, story, 28);
		body.setFormat(GardenUI.font(), 28, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		body.borderSize = 2;
		add(body);

		add(GardenUI.box(788, TOP, 8, Std.int(VIEW), 0xFF82757A, 8));
		bar = GardenUI.box(782, TOP, 20, 60, 0xFF9C7759, 20);
		add(bar);

		var picture = new FlxSprite(815, 210);
		if (Paths.fileExists('images/perfil/' + sheet.image + '.png', AssetType.IMAGE))
			picture.loadGraphic(Paths.image('perfil/' + sheet.image));
		else
		{
			// Sin foto todavía: la silueta de Fire o un cuadro oscuro
			if (key == 'VeryHot') picture.loadGraphic(Paths.image('perfil/Fire'));
			else picture.makeGraphic(200, 200, FlxColor.WHITE);
			picture.color = FlxColor.BLACK;
		}
		picture.setGraphicSize(200, 200);
		picture.updateHitbox();
		add(picture);
		if (!Paths.fileExists('images/perfil/' + sheet.image + '.png', AssetType.IMAGE))
			add(GardenUI.text('?', 815, 260, 200, 72));

		variant = null;
		if (key == 'Fire' || key == 'VeryHot')
		{
			variant = arrow(930, 520, 90, 100, key == 'VeryHot');
			add(variant);
		}
		add(GardenUI.box(985, 96, 50, 50, 0xFFD64550, 20));
		add(GardenUI.text('X', 985, 104, 50, 30));
		clip();
	}

	function clip()
	{
		var limit = Math.max(0, body.height - VIEW);
		scroll = FlxMath.bound(scroll, 0, limit);
		body.y = y + TOP - scroll;
		body.clipRect = new FlxRect(0, scroll, body.width, VIEW);
		bar.y = y + TOP + (limit > 0 ? scroll / limit : 0) * (VIEW - 60);
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		var mx = FlxG.mouse.x;
		var my = FlxG.mouse.y;
		if (FlxG.mouse.justPressed)
		{
			// X o tocar fuera: cerrar
			if ((mx > 975 && my < 160 && my > 80) || mx < 232 || mx > 1048 || my < 82 || my > 638)
			{
				closed = true;
				return;
			}
			if (variant != null && mx > 920 && my > 510)
			{
				FlxG.sound.play(Paths.sound('scrollMenu'));
				build(key == 'Fire' ? 'VeryHot' : 'Fire');
				return;
			}
			dragging = true;
			lastY = my;
		}
		if (FlxG.mouse.justReleased) dragging = false;
		if (dragging && FlxG.mouse.pressed)
		{
			scroll -= my - lastY;
			lastY = my;
			clip();
		}
	}
}
