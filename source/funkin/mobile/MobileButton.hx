package funkin.mobile;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxPoint;
import funkin.backend.assets.Paths;
import openfl.display.BitmapData;
import openfl.geom.ColorTransform;
import openfl.geom.Point;

class MobileButton extends FlxSprite
{
	public static var instances:Array<MobileButton> = [];

	public var animPrefix:String;
	public var onPress:Void->Void = null;
	public var enabled:Bool = true;
	public static var touchPadding:Float = 16;

	public var justPressed(get, never):Bool;

	var isStatic:Bool = true;
	var baseScale:Float = 1;
	var pressTimer:Float = 0;

	var lastCheckedFrame:Int = -1;
	var lastResult:Bool = false;

	static var frameCounter:Int = 0;
	static var frameCounterReady:Bool = false;

	public function new(x:Float = 0, y:Float = 0, image:String, animPrefix:String, scale:Float = 1)
	{
		super(x, y);

		if (!frameCounterReady)
		{
			frameCounterReady = true;
			FlxG.signals.preUpdate.add(() -> frameCounter++);
		}

		this.animPrefix = animPrefix;
		baseScale = scale;
		if (animPrefix == "mods") {
			isStatic = false;
			loadGraphic(modsLabel(), false, 0, 0, true);
		} else {
			var isPause = animPrefix == "pause";
			var dim = isPause ? 92 : 114;
			makeGraphic(dim, dim, 0x00000000, true);
			var shape = new openfl.display.Shape();
			var g = shape.graphics;
			g.lineStyle(3, 0xFFFFFF, 0.75);
			g.beginFill(0x10121A, 0.60);
			g.drawCircle(dim / 2, dim / 2, dim / 2 - 4);
			g.endFill();
			g.lineStyle();
			g.beginFill(0xFFFFFF, 0.95);
			if (isPause) {
				g.drawRoundRect(29, 25, 12, 42, 5);
				g.drawRoundRect(51, 25, 12, 42, 5);
			} else {
				for (i in 0...2) for (j in 0...2)
					g.drawRoundRect(30 + 30 * i, 30 + 30 * j, 24, 24, 6);
			}
			g.endFill();
			pixels.draw(shape);
		}
		dirty = true;
		this.scale.set(scale, scale);
		updateHitbox();
		scrollFactor.set();
		antialiasing = true;

		instances.push(this);
	}


	static function modsLabel():BitmapData
	{
		var letters:Array<BitmapData> = [];
		var gap = 6;
		var width = gap;
		var height = 0;
		try {
			var atlas = Paths.getFrames("menus/alphabet");
			for (ch in ["m", "o", "d", "s"]) {
				var frame = atlas.getByName('character-$ch-lowercase0000');
				if (frame == null) break;
				var letter = frame.paint();
				width += letter.width + gap;
				height = Std.int(Math.max(height, letter.height));
				letters.push(letter);
			}
		} catch (_:Dynamic) {}
		if (letters.length != 4) {
			for (letter in letters) letter.dispose();
			var text = new funkin.backend.FunkinText(0, 0, 0, "mods", 64);
			text.borderSize = 4;
			text.drawFrame(true);
			var result = text.framePixels.clone();
			text.destroy();
			return result;
		}

		var label = new BitmapData(width, height + 6, true, 0);
		var black = new ColorTransform(0, 0, 0, 1);
		var white = new ColorTransform(0, 0, 0, 1, 255, 255, 255);
		var x = gap;
		var point = new Point();
		for (index => letter in letters) {
			var y = height - letter.height + 3;
			letter.colorTransform(letter.rect, black);
			if (index == 1 || index == 3) {
				for (dx in -3...4) for (dy in -3...4) {
					if (dx * dx + dy * dy > 10) continue;
					point.setTo(x + dx, y + dy);
					label.copyPixels(letter, letter.rect, point, null, null, true);
				}
				letter.colorTransform(letter.rect, white);
			}
			point.setTo(x, y);
			label.copyPixels(letter, letter.rect, point, null, null, true);
			x += letter.width + gap;
			letter.dispose();
		}
		return label;
	}

	public static function createMods(?camera:FlxCamera, ?menuLeft:Float):MobileButton
	{
		var button = new MobileButton(0, 0, '', 'mods');
		button.x = 8 + funkin.backend.utils.ScreenUtil.safeLeft;
		button.y = 12 + funkin.backend.utils.ScreenUtil.safeTop;
		var width = Math.min(350, FlxG.width * 0.245);
		if (menuLeft != null && menuLeft > button.x + 90)
			width = Math.min(width, menuLeft - button.x - touchPadding - 4);
		var factor = width / button.frameWidth;
		button.scale.set(factor, factor);
		button.updateHitbox();
		if (camera != null)
			button.cameras = [camera];
		return button;
	}

	public static function createPause(?camera:FlxCamera):MobileButton
	{
		var button = new MobileButton(0, 0, '', 'pause', 0.8);
		button.x = FlxG.width - button.width - 18 - funkin.backend.utils.ScreenUtil.safeRight;
		button.y = 18 + funkin.backend.utils.ScreenUtil.safeTop;
		if (camera != null)
			button.cameras = [camera];
		return button;
	}

	public static function isBlocking():Bool
	{
		for (button in instances)
			if (button.isTouched(false))
				return true;
		return false;
	}

	public function acceptsTouch():Bool {
		if (!enabled || !exists || !alive || !visible || ExternalInput.touchDisabled) return false;
		if (FlxG.state == null || FlxG.state.subState == null) return true;
		if (animPrefix == "mods") return false;
		if (animPrefix == "pause")
			return FlxG.state.subState is funkin.game.cutscenes.Cutscene && FlxG.state.subState.subState == null;
		return true;
	}

	public function isTouched(justPressedOnly:Bool = true):Bool
	{
		if (!acceptsTouch())
			return false;

		var camera = getDefaultCamera();
		var point = FlxPoint.get();
		var result = false;

		#if FLX_TOUCH
		for (touch in FlxG.touches.list)
		{
			if ((justPressedOnly ? touch.justPressed : touch.pressed || touch.justReleased) && touchHits(touch.getWorldPosition(camera, point), camera))
			{
				result = true;
				break;
			}
		}
		#end

		#if FLX_MOUSE
		if (!result && #if FLX_TOUCH FlxG.touches.list.length == 0 && #end (justPressedOnly ? FlxG.mouse.justPressed : FlxG.mouse.pressed || FlxG.mouse.justReleased))
			result = touchHits(FlxG.mouse.getWorldPosition(camera, point), camera);
		#end

		point.put();
		return result;
	}

	public function containsScreenPoint(x:Float, y:Float):Bool
	{
		if (!acceptsTouch())
			return false;
		return x >= this.x - touchPadding && x <= this.x + width + touchPadding && y >= this.y - touchPadding && y <= this.y + height + touchPadding;
	}

	public function touchHits(point:FlxPoint, camera:FlxCamera):Bool
	{
		if (ExternalInput.touchDisabled)
			return false;
		var screen = getScreenPosition(null, camera);
		var px = point.x - camera.scroll.x;
		var py = point.y - camera.scroll.y;
		var result = px >= screen.x - touchPadding && px <= screen.x + width + touchPadding && py >= screen.y - touchPadding && py <= screen.y + height + touchPadding;
		screen.put();
		return result;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (justPressed)
		{
			pressTimer = 0.15;
			if (onPress != null)
				onPress();
		}

		if (isStatic)
		{
			if (pressTimer > 0)
				pressTimer -= elapsed;
			var target = pressTimer > 0 ? baseScale * 0.9 : baseScale;
			scale.x = scale.y = scale.x + (target - scale.x) * Math.min(1, elapsed * 20);
		}
	}

	override function draw()
	{
		if (ExternalInput.touchDisabled)
			return;
		super.draw();
	}

	function get_justPressed():Bool
	{
		if (lastCheckedFrame != frameCounter)
		{
			lastCheckedFrame = frameCounter;
			lastResult = isTouched(true);
		}
		return lastResult;
	}

	override function destroy()
	{
		instances.remove(this);
		onPress = null;
		super.destroy();
	}
}
