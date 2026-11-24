package util;

import flixel.FlxG;
import flixel.FlxSprite;
import openfl.display.Loader;
import openfl.display.LoaderInfo;
import openfl.net.FileReference;
import openfl.net.FileFilter;
import openfl.text.Font;
import flash.events.Event;
import flash.display.Bitmap;
import flash.display.BitmapData;

class ImageUtil
{
    public function onButtonOpen()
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
		fileReference.addEventListener(Event.COMPLETE, onImageOpen, false, 0, true);
		fileReference.load();
	}

	function onImageCancel(_):Void
	{
		trace("[IMAGE UTIL] - Process cancelled.");
	}

	function onImageOpen(e:Event):Void
	{
		var fileReference:FileReference = cast e.target;
		fileReference.removeEventListener(Event.COMPLETE, onImageOpen);

		var loader:Loader = new Loader();
		loader.contentLoaderInfo.addEventListener(Event.COMPLETE, onImageLoad);
		loader.loadBytes(fileReference.data);
	}

	function onImageLoad(e:Event):Void
	{
		var loader:Loader = cast(e.target.loader, Loader);
    	var bmp:Bitmap = cast(loader.content, Bitmap);
    	var bmpData:BitmapData = bmp.bitmapData;
        
        var image:FlxSprite = new FlxSprite();

		trace("Image loaded.");

        MemeState.openImageButton.x = FlxG.width - 150;
		MemeState.openImageButton.y  = FlxG.height - 50;
		MemeState.loadMeme(bmpData);
		MemeState.resetImagesButton.visible = true;
		MemeState.resetImagesPositionButton.visible = true;
		MemeState.imageLoaded = true;
	}
}