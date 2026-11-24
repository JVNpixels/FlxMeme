package;

import flash.display.Bitmap;
import flash.display.BitmapData;
import flash.events.Event;
import flash.geom.Matrix;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup;
import flixel.text.FlxInputText;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;
import openfl.display.Loader;
import openfl.display.LoaderInfo;
import openfl.filesystem.File;
import openfl.filters.BlurFilter;
import openfl.net.FileFilter;
import openfl.net.FileReference;
import openfl.text.Font;

class MemeState extends FlxState
{
	var version:String = "v1.0.4";

	var flixelMemeLogo:FlxSprite = new FlxSprite().loadGraphic("assets/images/flx-meme-logo.png");
	var openImageButton:FlxButton;

	var resetImagesButton:FlxButton;
	var resetImagesPositionButton:FlxButton;
	var centerTextsXButton:FlxButton;
	var centerTextsYButton:FlxButton;
	var resetTextsButton:FlxButton;
	var resetTextPositionsButton:FlxButton;

	var meme:FlxSprite = new FlxSprite().loadGraphic("assets/images/tempMeme.png"); // The center of it all!

	var versionText:FlxText = new FlxText();

	var grabbedElement:Dynamic;
	
	var topText:FlxText = new FlxText();
	var bottomText:FlxText = new FlxText();

	var topTextInput:FlxInputText = new FlxInputText(10, FlxG.height - (FlxG.height / 10) - 100, 0, "TOP TEXT", 24);
	var bottomTextInput:FlxInputText = new FlxInputText(10, FlxG.height - (FlxG.height / 10) - 50, 0, "BOTTOM TEXT", 24);
	var topTextColorInput:FlxInputText = new FlxInputText(10, FlxG.height - (FlxG.height / 10) + 0, 0, "TOP TEXT COLOR", 24);
	var bottomTextColorInput:FlxInputText = new FlxInputText(10, FlxG.height - (FlxG.height / 10) + 50, 0, "BOTTOM TEXT COLOR", 24);

	var watermarkEnabled:Bool = true;
	var uiToggled:Bool = true;

	var imageLoaded:Bool = false;

	var angleTopText:Int = 0;
	var angleBottomText:Int = 0;

	var angleImage:Int = 0;

	var initialTextY:Int = 510;

	var draggableImage:Bool = false;
	var draggableText:Bool = true;

	var memeScaleX:Float = 1.0;
	var memeScaleY:Float = 1.0;

	var topTween:FlxTween;
	var bottomTween:FlxTween;

	var cursorTween:FlxTween;

	var uiGroup:FlxGroup = new FlxGroup();

	var blur:BlurFilter = new BlurFilter(0, 0);
	public var subStateOpen:Bool = false;

	var topTextColor:FlxColor = FlxColor.WHITE;
	var bottomTextColor:FlxColor = FlxColor.WHITE;

	var background:FlxSprite = new FlxSprite().makeGraphic(1280, 960, FlxColor.BLACK);

	override public function create()
	{
		super.create();

		FlxG.camera.fade(FlxColor.BLACK, 1, true, null, true);

		FlxG.camera.filters = [blur];

		background.screenCenter();
		add(background);

		versionText.size = 24;
		versionText.text = version;
		versionText.x = FlxG.width - versionText.width;
		versionText.alpha = 0.5;

		topText.size = 64;
		topText.text = "TOP TEXT";
		topText.font = "assets/fonts/impact.ttf";
		topText.angle = angleTopText;
		topText.screenCenter(X);
		topText.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 3);

		bottomText.size = 64;
		bottomText.text = "BOTTOM TEXT";
		bottomText.font = "assets/fonts/impact.ttf";
		bottomText.angle = angleBottomText;
		bottomText.screenCenter(X);
		bottomText.y = FlxG.height - (FlxG.height / 10);
		bottomText.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 3);

		meme.visible = false;
		meme.angle = angleImage;
		add(meme);

		add(topText);
		add(bottomText);

		uiGroup.add(topTextInput);
		uiGroup.add(bottomTextInput);

		uiGroup.add(topTextColorInput);
		uiGroup.add(bottomTextColorInput);

		openImageButton = new FlxButton(0, 0, "Load - Image", onImageButtonOpen);
		openImageButton.setGraphicSize(200, 40);
		openImageButton.screenCenter();

		resetImagesButton = new FlxButton(10, 580, "Reset Meme", resetImage);
		resetImagesPositionButton = new FlxButton(10, 610, "Reset Meme POS", resetImagePosition);
		centerTextsXButton = new FlxButton(10, 640, "Center Texts X", centerTextsX);
		centerTextsYButton = new FlxButton(10, 670, "Center Texts Y", centerTextsY);
		resetTextPositionsButton = new FlxButton(10, 730, "Reset Text POS", resetTextPositions);
		resetTextsButton = new FlxButton(10, 700, "Reset Text", resetTexts);

		flixelMemeLogo.alpha = 0.75;
		uiGroup.add(flixelMemeLogo);
		uiGroup.add(versionText);
		uiGroup.add(openImageButton);

		uiGroup.add(resetImagesButton);
		uiGroup.add(resetImagesPositionButton);
		uiGroup.add(centerTextsXButton);
		uiGroup.add(centerTextsYButton);
		uiGroup.add(resetTextsButton);
		uiGroup.add(resetTextPositionsButton);

		resetImagesButton.visible = false;
		resetImagesPositionButton.visible = false;

		add(uiGroup);
	}

	public function centerTextsX()
	{
		topText.screenCenter(X);
		bottomText.screenCenter(X);
		trace("Centered texts on X-Axis.");
	}

	public function centerTextsY()
	{
		topText.screenCenter(Y);
		bottomText.screenCenter(Y);
		trace("Centered texts on Y-Axis.");
	}

	public function resetImagePosition()
	{
		meme.screenCenter();
		trace("Reset image.");
	}

	public function resetImage()
	{
		meme.loadGraphic("assets/images/tempMeme.png");
		trace("Reset image.");
	}

	public function resetTexts()
	{
		topText.text = "TOP TEXT";
		topTextInput.text = "TOP TEXT";
		bottomText.text = "BOTTOM TEXT";
		bottomTextInput.text = "BOTTOM TEXT";
		trace("Texts have been reset.");
	}

	public function resetTextPositions()
	{
		topText.screenCenter(X);
		topText.y = 0;
		bottomText.screenCenter(X);
		bottomText.y = FlxG.height - (FlxG.height / 10);
		trace("Text positions have been reset.");
	}

	public function onImageButtonOpen()
	{
		var fileReference:FileReference = new FileReference();
		fileReference.addEventListener(Event.SELECT, onImageSelect, false, 0, true);
		fileReference.addEventListener(Event.CANCEL, onImageCancel, false, 0, true);
		var filters:Array<FileFilter> = new Array<FileFilter>();
		filters.push(new FileFilter("PNG Files", "*.png"));
		filters.push(new FileFilter("JPEG Files", "*.jpg;*.jpeg"));
		fileReference.browse(filters);
	}

	function onImageSelect(e:Event):Void
	{
		var fileReference:FileReference = cast(e.target, FileReference);
		fileReference.addEventListener(Event.COMPLETE, onFileLoad, false, 0, true);
		fileReference.load();
	}

	function onImageCancel(_):Void
	{
		trace("[IMAGE] - Process cancelled.");
	}

	function onFileLoad(e:Event):Void
	{
		var fileReference:FileReference = cast e.target;
		fileReference.removeEventListener(Event.COMPLETE, onFileLoad);

		var loader:Loader = new Loader();
		loader.contentLoaderInfo.addEventListener(Event.COMPLETE, onImageLoad);
		loader.loadBytes(fileReference.data);
	}

	function onImageLoad(e:Event):Void
	{
		var loader:Loader = cast(e.target.loader, Loader);
    	var bmp:Bitmap = cast(loader.content, Bitmap);
    	var bmpData:BitmapData = bmp.bitmapData;

		trace("Image loaded.");
		openImageButton.setPosition(FlxG.width - 150, FlxG.height - 50);
		meme.loadGraphic(bmpData);
		meme.visible = true;
		meme.screenCenter();
		resetImagesButton.visible = true;
		resetImagesPositionButton.visible = true;
		imageLoaded = true;
	}



	

	public function onFontButtonOpen()
	{
		var fileReference:File = new File();
		fileReference.addEventListener(Event.SELECT, onFontSelect, false, 0, true);
		fileReference.addEventListener(Event.CANCEL, onFontCancel, false, 0, true);
		var filters:Array<FileFilter> = new Array<FileFilter>();
		filters.push(new FileFilter("TTF Files", "*.ttf"));
		filters.push(new FileFilter("OTF Files", "*.otf"));
		fileReference.browse(filters);
	}

	function onFontSelect(e:Event):Void
	{
		var fileReference:File = cast(e.target, File);

		var font:Font = Font.fromFile(fileReference.nativePath);

		Font.registerFont(font);
		
		topText.font = font.fontName;
		bottomText.font = font.fontName;
	}

	function onFontCancel(_):Void
	{
		trace("[FONTS] - Process cancelled.");
	}






	public function toggleWatermark()
	{
		watermarkEnabled = !watermarkEnabled;
		trace("Watermark Enabled ? - " + watermarkEnabled);
	}

	public function toggleCursor()
	{
		FlxG.mouse.visible = !FlxG.mouse.visible;
		trace("Cursor Visible ? - " + FlxG.mouse.visible);
	}

	public function toggleUi()
	{
		uiGroup.visible = !uiGroup.visible;

		if (imageLoaded)
		{
			resetImagesButton.visible = !resetImagesButton.visible;
			resetImagesPositionButton.visible = !resetImagesPositionButton.visible;
		} else {
			resetImagesButton.visible = false;
			resetImagesPositionButton.visible = false;
		}

		uiToggled = !uiToggled;
		trace("UI toggled ? - " + uiToggled);
	}

	public function substateBlurApply()
	{
		subStateOpen = !subStateOpen;
		FlxTween.cancelTweensOf(blur);
			
		if (!subStateOpen)
		{
			FlxTween.tween(blur, {blurX: 10, blurY: 10}, 1, {type: FlxTweenType.ONESHOT, ease: FlxEase.expoOut});
		} else {
			FlxTween.tween(blur, {blurX: 0, blurY: 0}, 1, {type: FlxTweenType.ONESHOT, ease: FlxEase.expoOut});
		}
	}

	override public function update(elapsed:Float)
	{
		super.update(elapsed);

		topText.text = topTextInput.text;
		bottomText.text = bottomTextInput.text;

		if (topTextColorInput.hasFocus && FlxG.keys.justPressed.ENTER)
		{
			topTextColor = FlxColor.fromString(topTextColorInput.text);
			topText.color = topTextColor;

			if (topText.color != FlxColor.TRANSPARENT)
			{
				FlxG.sound.play("assets/sounds/color/color.ogg").pitch = FlxG.random.float(0.8, 1.2);
			} else {
				FlxG.sound.play("assets/sounds/error/error.ogg").pitch = FlxG.random.float(0.8, 1.2);
			}
		}

		if (bottomTextColorInput.hasFocus && FlxG.keys.justPressed.ENTER)
		{
			bottomTextColor = FlxColor.fromString(bottomTextColorInput.text);
			bottomText.color = bottomTextColor;
			
			if (bottomText.color != FlxColor.TRANSPARENT)
			{
				FlxG.sound.play("assets/sounds/color/color.ogg").pitch = FlxG.random.float(0.8, 1.2);
			} else {
				FlxG.sound.play("assets/sounds/error/error.ogg").pitch = FlxG.random.float(0.8, 1.2);
			}
		}

		if (FlxG.keys.pressed.CONTROL && FlxG.keys.justPressed.F) onFontButtonOpen();
		if (FlxG.keys.pressed.CONTROL && FlxG.keys.pressed.SHIFT && FlxG.keys.justPressed.R) FlxG.switchState(MemeState.new);

		if ((topTextInput.hasFocus || topTextColorInput.hasFocus) && FlxG.keys.justPressed.ANY)
		{
			FlxG.sound.play("assets/sounds/type/type.ogg").pitch = FlxG.random.float(0.8, 1.2);
			if (topTween != null) topTween.cancel();
			topText.scale.set(1.1, 1.1);
			topTween = FlxTween.tween(topText.scale, {x: 1, y: 1}, 0.5, {ease: FlxEase.quadOut});
		} 

		if ((bottomTextInput.hasFocus || bottomTextColorInput.hasFocus) && FlxG.keys.justPressed.ANY)
		{
			FlxG.sound.play("assets/sounds/type/type.ogg").pitch = FlxG.random.float(0.8, 1.2);
			if (bottomTween != null) bottomTween.cancel();
			bottomText.scale.set(1.1, 1.1);
			bottomTween = FlxTween.tween(bottomText.scale, {x: 1, y: 1}, 0.5, {ease: FlxEase.quadOut});
		} 

		topText.angle = angleTopText;
		bottomText.angle = angleBottomText;

		meme.angle = angleImage;

		meme.scale.set(memeScaleX, memeScaleY);
		meme.updateHitbox();

		if (FlxG.mouse.overlaps(meme) && draggableImage)
		{
			meme.alpha = 0.5;
			if (FlxG.mouse.pressed)
			{
				meme.setPosition(FlxG.mouse.getPosition().x - meme.width / 2,  FlxG.mouse.getPosition().y - meme.height / 2);

				if (FlxG.keys.justPressed.E)
				{
					angleImage += 10;
					FlxG.sound.play("assets/sounds/rotate/right/rotateRight.ogg");
				} else if (FlxG.keys.justPressed.Q) {
					angleImage -= 10;
					FlxG.sound.play("assets/sounds/rotate/left/rotateLeft.ogg");
				} else if (FlxG.keys.justPressed.ONE) {
					angleImage = 0;
					FlxG.sound.play("assets/sounds/rotate/reset/rotateReset.ogg");
				}

				if (FlxG.keys.justPressed.TWO)
				{
					memeScaleX += 0.05;
					FlxG.sound.play("assets/sounds/size/up/sizeUp.ogg");
				} else if (FlxG.keys.justPressed.THREE) {
					memeScaleX -= 0.05;
					FlxG.sound.play("assets/sounds/size/down/sizeDown.ogg");
				} else if (FlxG.keys.justPressed.FOUR) {
					memeScaleY += 0.05;
					FlxG.sound.play("assets/sounds/size/up/sizeUp.ogg");
				} else if (FlxG.keys.justPressed.FIVE) {
					memeScaleY -= 0.05;
					FlxG.sound.play("assets/sounds/size/down/sizeDown.ogg");
				} else if (FlxG.keys.justPressed.SIX) {
					memeScaleX = 1.0;
					FlxG.sound.play("assets/sounds/size/reset/sizeReset.ogg");
				} else if (FlxG.keys.justPressed.SEVEN) {
					memeScaleY = 1.0;
					FlxG.sound.play("assets/sounds/size/reset/sizeReset.ogg");
				}
			}
		} else {
			meme.alpha = 1;
		}

		if (FlxG.mouse.overlaps(topText) && draggableText)
		{
			topText.alpha = 0.5;
			if (FlxG.mouse.pressed)
			{
				topText.setPosition(FlxG.mouse.getPosition().x - topText.width / 2,  FlxG.mouse.getPosition().y - topText.height / 2);
				
				if (FlxG.keys.justPressed.E)
				{
					angleTopText += 10;
					FlxG.sound.play("assets/sounds/rotate/right/rotateRight.ogg");
				} else if (FlxG.keys.justPressed.Q) {
					angleTopText -= 10;
					FlxG.sound.play("assets/sounds/rotate/left/rotateLeft.ogg");
				} else if (FlxG.keys.justPressed.ONE) {
					angleTopText = 0;
					FlxG.sound.play("assets/sounds/rotate/reset/rotateReset.ogg");
				}

				if (FlxG.keys.justPressed.TWO)
				{
					topText.size = topText.size + 4;
					FlxG.sound.play("assets/sounds/size/up/sizeUp.ogg");
				} else if (FlxG.keys.justPressed.THREE) {
					topText.size = topText.size - 4;
					FlxG.sound.play("assets/sounds/size/down/sizeDown.ogg");
				} else if (FlxG.keys.justPressed.FOUR) {
					topText.size = 64;
					FlxG.sound.play("assets/sounds/size/reset/sizeReset.ogg");
				}
			}
		} else {
			topText.alpha = 1;
		}

		if (FlxG.mouse.overlaps(bottomText) && draggableText)
		{
			bottomText.alpha = 0.5;
			if (FlxG.mouse.pressed)
			{
				bottomText.setPosition(FlxG.mouse.getPosition().x - bottomText.width / 2,  FlxG.mouse.getPosition().y - bottomText.height / 2);

				if (FlxG.keys.justPressed.E)
				{
					angleBottomText += 10;
					FlxG.sound.play("assets/sounds/rotate/right/rotateRight.ogg");
				} else if (FlxG.keys.justPressed.Q) {
					angleBottomText -= 10;
					FlxG.sound.play("assets/sounds/rotate/left/rotateLeft.ogg");
				} else if (FlxG.keys.justPressed.ONE) {
					angleBottomText = 0;
					FlxG.sound.play("assets/sounds/rotate/reset/rotateReset.ogg");
				}

				if (FlxG.keys.justPressed.TWO)
				{
					bottomText.size = bottomText.size + 4;
					FlxG.sound.play("assets/sounds/size/up/sizeUp.ogg");
				} else if (FlxG.keys.justPressed.THREE) {
					bottomText.size = bottomText.size - 4;
					FlxG.sound.play("assets/sounds/size/down/sizeDown.ogg");
				} else if (FlxG.keys.justPressed.FOUR) {
					bottomText.size = 64;
					FlxG.sound.play("assets/sounds/size/reset/sizeReset.ogg");
				}
			}
		} else {
			bottomText.alpha = 1;
		}

		if (FlxG.keys.justPressed.F1) toggleWatermark();

		if (FlxG.keys.justPressed.F2) toggleCursor();
		if (FlxG.keys.justPressed.F3) toggleUi();

		if (FlxG.keys.justPressed.F4)
		{
			toggleWatermark();
			toggleCursor();
			toggleUi();
		}

		if (FlxG.keys.justPressed.F5) draggableImage = !draggableImage;
		if (FlxG.keys.justPressed.F6) draggableText = !draggableText;

		if (FlxG.mouse.justPressed)
		{
			if (cursorTween != null) cursorTween.cancel();
			cursorTween = FlxTween.tween(FlxG.mouse.cursor, {scaleX: 0.75, scaleY: 0.75}, 0.1, {ease: FlxEase.quadOut});
			FlxG.sound.play("assets/sounds/clicks/press/clickPress.ogg").pitch = FlxG.random.float(0.8, 1.2);
		}

		if (FlxG.mouse.justReleased)
		{
			if (cursorTween != null) cursorTween.cancel();
			cursorTween = FlxTween.tween(FlxG.mouse.cursor, {scaleX: 1, scaleY: 1}, 0.1, {ease: FlxEase.quadOut});
			FlxG.sound.play("assets/sounds/clicks/release/clickRelease.ogg").pitch = FlxG.random.float(0.8, 1.2);
		}

		if (FlxG.keys.pressed.CONTROL && FlxG.keys.justPressed.I) substateBlurApply();

		flixelMemeLogo.visible = watermarkEnabled;
	}
}