package mobile.backend.java;

import android.view.SurfaceView;
import android.view.View;
import android.view.ViewGroup;
import org.haxe.extension.Extension;

/**
 * Baja la resolución real: la vista del juego se hace más pequeña (dibuja menos píxeles)
 * y se amplía hasta llenar la pantalla. Android ajusta solo los toques.
 */
public class RenderScale
{
	public static void set(final int percent)
	{
		Extension.mainActivity.runOnUiThread(new Runnable()
		{
			public void run()
			{
				final SurfaceView surface = find(Extension.mainActivity.getWindow().getDecorView());
				if (surface == null) return;

				final View parent = (View) surface.getParent();
				final float scale = Math.min(100, percent) / 100f;
				ViewGroup.LayoutParams params = surface.getLayoutParams();

				if (scale >= 1f)
				{
					params.width = ViewGroup.LayoutParams.MATCH_PARENT;
					params.height = ViewGroup.LayoutParams.MATCH_PARENT;
				}
				else
				{
					params.width = Math.round(parent.getWidth() * scale);
					params.height = Math.round(parent.getHeight() * scale);
				}
				surface.setLayoutParams(params);

				// Se amplía cuando ya tiene su tamaño nuevo
				surface.post(new Runnable()
				{
					public void run()
					{
						surface.setPivotX(0);
						surface.setPivotY(0);
						surface.setScaleX(1f / scale);
						surface.setScaleY(1f / scale);
						surface.setTranslationX(-surface.getLeft());
						surface.setTranslationY(-surface.getTop());
					}
				});
			}
		});
	}

	private static SurfaceView find(View view)
	{
		if (view instanceof SurfaceView) return (SurfaceView) view;
		if (view instanceof ViewGroup)
		{
			ViewGroup group = (ViewGroup) view;
			for (int i = 0; i < group.getChildCount(); i++)
			{
				SurfaceView found = find(group.getChildAt(i));
				if (found != null) return found;
			}
		}
		return null;
	}
}
