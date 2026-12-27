package states;

// Escala de resolución (100 %, 75 % o 50 %)
class RenderQuality
{
	static var applied:Int = 100;

	public static function apply()
	{
		var percent = Std.parseInt(ClientPrefs.data.renderScale);
		if (percent == null || percent == applied) return;
		applied = percent;
		#if android
		lime.system.JNI.createStaticMethod('mobile/backend/java/RenderScale', 'set', '(I)V')(percent);
		#end
	}
}
