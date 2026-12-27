package mobile.backend.java;

import android.graphics.Matrix;
import android.view.MotionEvent;
import android.view.SurfaceView;
import android.view.View;
import android.view.ViewGroup;
import org.haxe.extension.Extension;

/** Baja la resolución real: la superficie del juego es más pequeña y Android la agranda. */
public class RenderScale
{
	public static void set(final int percent)
	{
		Extension.mainActivity.runOnUiThread(new Runnable()
		{
			public void run()
			{
				final SurfaceView surface = find(Extension.mainActivity.getWindow().getDecorView());
				if (surface == null || surface.getWidth() <= 0) return;

				final float scale = percent / 100f;
				if (percent >= 100) surface.getHolder().setSizeFromLayout();
				else surface.getHolder().setFixedSize(Math.round(surface.getWidth() * scale), Math.round(surface.getHeight() * scale));

				// Los toques tienen que ir a la misma escala que la imagen
				if (surface instanceof View.OnTouchListener)
				{
					final View.OnTouchListener original = (View.OnTouchListener) surface;
					surface.setOnTouchListener(new View.OnTouchListener()
					{
						public boolean onTouch(View view, MotionEvent event)
						{
							MotionEvent copy = MotionEvent.obtain(event);
							Matrix matrix = new Matrix();
							matrix.setScale(Math.min(1f, scale), Math.min(1f, scale));
							copy.transform(matrix);
							boolean result = original.onTouch(view, copy);
							copy.recycle();
							return result;
						}
					});
				}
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
