package flixel;

import openfl.display.BitmapData;
import openfl.geom.ColorTransform;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxFrame;
import flixel.graphics.tile.FlxDrawBaseItem;
import flixel.graphics.tile.FlxDrawTrianglesItem;
import flixel.graphics.tile.FlxDrawQuadsItem;
import flixel.math.FlxMatrix;
import flixel.system.FlxAssets.FlxShader;
import openfl.display.BlendMode;
import flixel.FlxCamera;

using flixel.util.FlxColorTransformUtil;

/**
 * CNE 兼容层：把 flixel 的绘制批处理从相机剥离成独立对象。
 * 基线 = FunkinCrew/flixel @141f23c（V-Slice 0.8.7 实际使用的版本），
 * 因此这里只保留 141f23c 存在的字段（无 wrapMode / depthCompareMode / culling / blendTarget）。
 */
@:access(flixel.FlxCamera)
class FlxLayer extends FlxBasic
{
	var _currentDrawItem:FlxDrawBaseItem<Dynamic>;
	var _headOfDrawStack:FlxDrawBaseItem<Dynamic>;
	var _headTiles:FlxDrawQuadsItem;
	var _headTriangles:FlxDrawTrianglesItem;

	static var _storageTilesHead:FlxDrawQuadsItem;
	static var _storageTrianglesHead:FlxDrawTrianglesItem;

	public function new()
	{
		super();
		FlxG.signals.preDraw.add(clearDrawStack);
	}

	override function destroy():Void
	{
		FlxG.signals.preDraw.remove(clearDrawStack);
		super.destroy();
	}

	@:noCompletion
	public function startQuadBatch(graphic:FlxGraphic, colored:Bool, hasColorOffsets:Bool = false, ?blend:BlendMode, smooth:Bool = false, ?shader:FlxShader)
	{
		#if FLX_RENDER_TRIANGLE
		return startTrianglesBatch(graphic, smooth, colored, blend, hasColorOffsets, shader);
		#else
		if (blend == null) blend = openfl.display.BlendMode.NORMAL;

		if (_currentDrawItem != null
			&& _currentDrawItem.type == flixel.graphics.tile.FlxDrawBaseItem.FlxDrawItemType.TILES
			&& _headTiles.graphics == graphic
			&& _headTiles.colored == colored
			&& _headTiles.hasColorOffsets == hasColorOffsets
			&& _headTiles.blend == blend
			&& _headTiles.antialiasing == smooth
			&& _headTiles.shader == shader)
		{
			return _headTiles;
		}

		var item = _storageTilesHead;
		if (item != null) _storageTilesHead = _storageTilesHead.nextTyped;
		else item = new flixel.graphics.tile.FlxDrawQuadsItem();

		item.graphics = graphic;
		item.antialiasing = smooth;
		item.colored = colored;
		item.hasColorOffsets = hasColorOffsets;
		item.blend = blend;
		item.shader = shader;
		item.reset();

		item.nextTyped = _headTiles;
		_headTiles = item;

		if (_headOfDrawStack == null) _headOfDrawStack = item;
		if (_currentDrawItem != null) _currentDrawItem.next = item;
		_currentDrawItem = item;

		return item;
		#end
	}

	@:noCompletion
	public function startTrianglesBatch(graphic:FlxGraphic, smoothing:Bool = false, isColored:Bool = false, ?blend:BlendMode, ?hasColorOffsets:Bool,
			?shader:FlxShader):FlxDrawTrianglesItem
	{
		if (blend == null) blend = openfl.display.BlendMode.NORMAL;

		if (_currentDrawItem != null
			&& _currentDrawItem.type == flixel.graphics.tile.FlxDrawBaseItem.FlxDrawItemType.TRIANGLES
			&& _headTriangles.graphics == graphic
			&& _headTriangles.antialiasing == smoothing
			&& _headTriangles.colored == isColored
			&& _headTriangles.blend == blend
			&& _headTriangles.hasColorOffsets == hasColorOffsets
			&& _headTriangles.shader == shader)
			return _headTriangles;

		return getNewDrawTrianglesItem(graphic, smoothing, isColored, blend, hasColorOffsets, shader);
	}

	@:noCompletion
	public function getNewDrawTrianglesItem(graphic:FlxGraphic, smoothing:Bool = false, isColored:Bool = false, ?blend:BlendMode, ?hasColorOffsets:Bool,
			?shader:FlxShader):FlxDrawTrianglesItem
	{
		if (blend == null) blend = openfl.display.BlendMode.NORMAL;

		var item = _storageTrianglesHead;
		if (item != null) _storageTrianglesHead = _storageTrianglesHead.nextTyped;
		else item = new flixel.graphics.tile.FlxDrawTrianglesItem();

		item.graphics = graphic;
		item.antialiasing = smoothing;
		item.colored = isColored;
		item.blend = blend;
		item.hasColorOffsets = hasColorOffsets;
		item.shader = shader;
		item.reset();

		item.nextTyped = _headTriangles;
		_headTriangles = item;

		if (_headOfDrawStack == null) _headOfDrawStack = item;
		if (_currentDrawItem != null) _currentDrawItem.next = item;
		_currentDrawItem = item;

		return item;
	}

	@:allow(flixel.system.frontEnds.CameraFrontEnd)
	function clearDrawStack():Void
	{
		var currTiles = _headTiles;
		var newTilesHead;

		while (currTiles != null)
		{
			newTilesHead = currTiles.nextTyped;
			currTiles.reset();
			currTiles.nextTyped = _storageTilesHead;
			_storageTilesHead = currTiles;
			currTiles = newTilesHead;
		}

		var currTriangles:FlxDrawTrianglesItem = _headTriangles;
		var newTrianglesHead:FlxDrawTrianglesItem;

		while (currTriangles != null)
		{
			newTrianglesHead = currTriangles.nextTyped;
			currTriangles.reset();
			currTriangles.nextTyped = _storageTrianglesHead;
			_storageTrianglesHead = currTriangles;
			currTriangles = newTrianglesHead;
		}

		_currentDrawItem = null;
		_headOfDrawStack = null;
		_headTiles = null;
		_headTriangles = null;
	}

	public function drawPixels(sprite:FlxSprite, camera:FlxCamera, ?frame:FlxFrame, ?pixels:BitmapData, matrix:FlxMatrix, ?transform:ColorTransform,
			?blend:BlendMode, ?smoothing:Bool = false, ?shader:FlxShader):Void
	{
		var cameraExists = false;
		for (cam in cameras)
		{
			if (cam == camera)
			{
				cameraExists = true;
				break;
			}
		}

		if (!cameraExists)
		{
			FlxG.log.warn('Camera ${camera} is not added to the layer, drawing normally');
			camera.drawPixels(frame, pixels, matrix, transform, blend, smoothing, shader);
			return;
		}

		if (FlxG.renderBlit)
		{
			camera._helperMatrix.copyFrom(matrix);

			if (camera._useBlitMatrix)
			{
				camera._helperMatrix.concat(camera._blitMatrix);
				camera.buffer.draw(pixels, camera._helperMatrix, null, null, null, (smoothing || camera.antialiasing));
			}
			else
			{
				camera._helperMatrix.translate(-camera.viewMarginLeft, -camera.viewMarginTop);
				camera.buffer.draw(pixels, camera._helperMatrix, null, blend, null, (smoothing || camera.antialiasing));
			}
		}
		else
		{
			var isColored = (transform != null && transform.hasRGBMultipliers());
			var hasColorOffsets:Bool = (transform != null && transform.hasRGBAOffsets());

			if (camera.angle != 0)
			{
				matrix.translate(-camera.width / 2, -camera.height / 2);
				matrix.rotate(Math.PI / 180 * camera.angle);
				matrix.translate(camera.width / 2, camera.height / 2);
			}

			#if FLX_RENDER_TRIANGLE
			var drawItem:FlxDrawTrianglesItem = startTrianglesBatch(frame.parent, smoothing, isColored, blend, hasColorOffsets, shader);
			#else
			var drawItem = startQuadBatch(frame.parent, isColored, hasColorOffsets, blend, smoothing, shader);
			#end
			drawItem.addQuad(frame, matrix, transform);
		}
	}

	public function injectDrawCall(camera:FlxCamera, drawItem:FlxDrawQuadsItem):Void
	{
		drawItem.next = null;

		if (camera._headOfDrawStack == null)
		{
			camera._headOfDrawStack = drawItem;
		}
		else
		{
			camera._currentDrawItem.next = drawItem;
		}

		camera._currentDrawItem = drawItem;
	}

	public override function draw()
	{
		if (_headTiles != null)
		{
			injectDrawCall(camera, _headTiles);
		}
	}
}
