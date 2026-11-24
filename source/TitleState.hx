package;

import flixel.FlxG;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxGridOverlay;

class TitleState extends FlxState
{
	var grid:FlxBackdrop = new FlxBackdrop(FlxGridOverlay.createGrid(40, 40, 80, 80, true, 0x33FFFFFF, 0x0));
	var topText:FlxText = new FlxText();

	override public function create()
	{
		super.create();

		FlxG.camera.fade(FlxColor.BLACK, 1, true, null, true);

		grid.velocity.set(20, 20);

		add(grid);

		topText.size = 64;
		topText.text = "FlxMeme";
		topText.font = "assets/fonts/impact.ttf";
		topText.screenCenter();
		topText.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 3);

		add(topText);
	}

	override public function update(elapsed:Float)
	{
		super.update(elapsed);

		if (FlxG.keys.justPressed.ENTER) FlxG.switchState(MemeState.new);
	}
}