/*
 * Copyright (C) 2025 Mobile Porting Team
 *
 * Permission is hereby granted, free of charge, to any person obtaining a
 * copy of this software and associated documentation files (the "Software"),
 * to deal in the Software without restriction, including without limitation
 * the rights to use, copy, modify, merge, publish, distribute, sublicense,
 * and/or sell copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
 * DEALINGS IN THE SOFTWARE.
 */

package mobile.backend;

import flixel.system.scaleModes.BaseScaleMode;

/**
 * ...
 * @author: Karim Akra
 */
class MobileScaleMode extends BaseScaleMode
{
	public static var allowWideScreen(default, set):Bool = true;

	static inline var BASE_WIDTH:Int = 1280;
	static inline var BASE_HEIGHT:Int = 720;

	override function updateGameSize(Width:Int, Height:Int):Void
	{
		if (ClientPrefs.data.wideScreen && allowWideScreen)
		{
			var realRatio:Float = Width / Height;
			var newWidth:Int = BASE_WIDTH;
			var newHeight:Int = BASE_HEIGHT;

			// نزيد مساحة الرسم في الاتجاه الأطول من الشاشة
			if (realRatio > BASE_WIDTH / BASE_HEIGHT)
				newWidth = Math.ceil(BASE_HEIGHT * realRatio);
			else
				newHeight = Math.ceil(BASE_WIDTH / realRatio);

			setDrawSize(newWidth, newHeight);
			super.updateGameSize(Width, Height);
		}
		else
		{
			setDrawSize(BASE_WIDTH, BASE_HEIGHT);

			var ratio:Float = FlxG.width / FlxG.height;
			var realRatio:Float = Width / Height;

			var scaleY:Bool = realRatio < ratio;

			if (scaleY)
			{
				gameSize.x = Width;
				gameSize.y = Math.floor(gameSize.x / ratio);
			}
			else
			{
				gameSize.y = Height;
				gameSize.x = Math.floor(gameSize.y * ratio);
			}
		}
	}

	function setDrawSize(newWidth:Int, newHeight:Int):Void
	{
		var oldWidth:Int = FlxG.width;
		var oldHeight:Int = FlxG.height;

		@:privateAccess {
			FlxG.width = newWidth;
			FlxG.height = newHeight;
		}

		// توسيع الكاميرات التي تغطي الشاشة كاملة فقط
		if (FlxG.cameras == null) return;

		for (cam in FlxG.cameras.list)
			if (cam != null && cam.width == oldWidth && cam.height == oldHeight)
				cam.setSize(newWidth, newHeight);
	}

	override function updateGamePosition():Void
	{
		if (ClientPrefs.data.wideScreen && allowWideScreen)
			FlxG.game.x = FlxG.game.y = 0;
		else
			super.updateGamePosition();
	}

	@:noCompletion
	private static function set_allowWideScreen(value:Bool):Bool
	{
		allowWideScreen = value;
		FlxG.scaleMode = new MobileScaleMode();
		return value;
	}
}
