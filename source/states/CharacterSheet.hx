package states;

import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxRect;
import flixel.util.FlxSpriteUtil;
import openfl.utils.AssetType;

private typedef Sheet = {title:String, image:String, song:String, songName:String, text:String, ending:String};

// Ficha de un personaje: historia y final (se desbloquea al pasar su canción)
class CharacterSheet extends FlxSpriteGroup
{
	static inline var TOP:Float = 255;
	static inline var VIEW:Float = 345;

	public var closed:Bool = false;

	var key:String;
	var body:FlxText;
	var bar:FlxSprite;
	var scroll:Float = 0;
	var lastY:Float = 0;
	var dragging:Bool = false;
	var variant:FlxSprite; // flecha entre los dos Fire
	var ending:Bool = false; // pestaña abierta

	static function tone(key:String):FlxColor
	{
		return switch (key)
		{
			case 'Crack': 0xFF8E44AD;
			case 'Fire': 0xFF9BBF1F;
			case 'Max': 0xFFD04A8C;
			case 'Dashy': 0xFF1F7FC4;
			case 'Waty': 0xFF2FA7C9;
			case 'VeryHot': 0xFFE8641E;
			default: 0xFF4B3A7A;
		}
	}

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
		add(GardenUI.box(-300, 0, 1880, 720, 0xCC000000, 0));
		this.key = key;
		build(key);
	}

	function build(value:String)
	{
		while (members.length > 1)
		{
			var old = members[members.length - 1];
			remove(old, true);
			old.destroy();
		}
		if (value != key) ending = false;
		key = value;
		scroll = 0;
		var sheet = data(key);
		var color = tone(key);

		// Carpeta: pestaña, borde de color y hoja
		add(GardenUI.box(190, 52, 330, 80, color));
		add(GardenUI.box(170, 90, 940, 560, color, 40));
		add(GardenUI.box(188, 108, 904, 524, 0xFFF3E3C3));
		add(GardenUI.text('EXPEDIENTE', 190, 60, 330, 30));
		var title = GardenUI.text(StringTools.replace(sheet.title, '-', ' '), 200, 122, 620, 46);
		title.color = color.getLightened(0.55);
		add(title);

		var open = SongBook.passed(sheet.song);
		add(GardenUI.box(220, 190, 270, 52, ending ? 0xFF8A7A66 : color, 24));
		add(GardenUI.box(510, 190, 270, 52, ending ? color : 0xFF8A7A66, 24));
		add(GardenUI.text('HISTORIA', 220, 200, 270, 28));
		add(GardenUI.text(open ? 'FINAL' : 'BLOQUEADO', 510, 200, 270, 28));

		var story = clean(ending ? (open ? sheet.ending : 'Pasa ' + sheet.songName + ' para leer este final') : sheet.text);
		body = new FlxText(225, TOP, 560, story, 28);
		body.setFormat(GardenUI.font(), 28, 0xFF3A2414, LEFT);
		add(body);
		add(GardenUI.box(805, TOP, 8, Std.int(VIEW), 0xFFC9B48E, 8));
		bar = GardenUI.box(799, TOP, 20, 60, color, 20);
		add(bar);

		// Foto enmarcada
		add(GardenUI.box(842, 170, 224, 244, color.getDarkened(0.3), 16));
		add(GardenUI.box(852, 180, 204, 224, FlxColor.WHITE, 8));
		var exists = Paths.fileExists('images/perfil/' + sheet.image + '.png', AssetType.IMAGE);
		var picture = new FlxSprite(859, 195);
		if (exists) picture.loadGraphic(Paths.image('perfil/' + sheet.image));
		else picture.makeGraphic(190, 190, 0xFF333333);
		picture.setGraphicSize(190, 190);
		picture.updateHitbox();
		picture.angle = -3;
		add(picture);

		variant = null;
		if (key == 'Fire' || key == 'VeryHot')
		{
			variant = arrow(920, 500, 90, 100, key == 'VeryHot');
			add(variant);
			add(GardenUI.text(key == 'Fire' ? 'Very Hot' : 'Overheat', 855, 600, 220, 22));
		}
		add(GardenUI.box(1060, 66, 66, 66, 0xFFD64550, 30));
		add(GardenUI.text('X', 1060, 78, 66, 34));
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
			if ((mx > 1050 && my > 56 && my < 140) || mx < 170 || mx > 1126 || my < 52 || my > 650)
			{
				closed = true;
				return;
			}
			if (my > 190 && my < 242 && mx > 220 && mx < 780)
			{
				ending = mx > 500;
				FlxG.sound.play(Paths.sound('scrollMenu'));
				build(key);
				return;
			}
			if (variant != null && mx > 900 && mx < 1030 && my > 490)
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
