package;

import flixel.FlxGame;
import openfl.display.Sprite;
import openfl.display.FPS;

class Main extends Sprite
{
	var fps:FPS = new FPS(0, 0);

	public function new()
	{
		super();

		var game:FlxGame = new FlxGame(1280, 960, TitleState);
		addChild(game);
	}
}