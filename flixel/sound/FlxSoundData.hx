package flixel.sound;

import lime.media.AudioBuffer;
import lime.utils.UInt8Array;

/**
 * [CNE 兼容层] CNE 的 `FlxSoundData` 是「解码后的 PCM + 声道/采样率」这层壳，包着 CNE fork 的
 * lime `AudioBuffer`。FunkinCrew 的 flixel 没有这个类，但它的 lime **有** `AudioBuffer`
 * （`channels` / `sampleRate` / `bitsPerSample` / `data:UInt8Array`），
 * 而且 openfl 的 `Sound` 内部就持有一份（`Sound.__buffer`）。
 *
 * 所以这里把 `FlxSoundData` 做成 `AudioBuffer` 的薄包装：`FlxSound.data` 直接从
 * `_sound.__buffer` 取，`AudioAnalyzer` 就能像 CNE 原版那样读真实 PCM 做频谱/波形。
 */
class FlxSoundData
{
	/** [CNE 兼容] CNE 用静态开关控制音乐是否走流式（本实现仅记录，不改变行为）**/
	public static var allowStreaming:Bool = false;

	/** 底层 lime 音频缓冲（可能为 null：流式且尚未解码完时）**/
	public var buffer(default, null):AudioBuffer;

	public var channels(default, null):Int = 2;
	public var sampleRate(default, null):Int = 44100;
	public var bitsPerSample(default, null):Int = 16;

	public var isDestroyed(default, null):Bool = false;

	public var byteRate(get, never):Int;

	inline function get_byteRate():Int
		return (bitsPerSample >> 3) * channels;

	/** 兼容 CNE 代码里的 `data.buffer.data.buffer` 写法（UInt8Array -> ArrayBuffer）**/
	public var data(get, never):UInt8Array;

	inline function get_data():UInt8Array
		return (buffer == null) ? null : buffer.data;

	public function new(?buffer:AudioBuffer)
	{
		this.buffer = buffer;
		if (buffer != null)
		{
			if (buffer.channels > 0) channels = buffer.channels;
			if (buffer.sampleRate > 0) sampleRate = buffer.sampleRate;
			if (buffer.bitsPerSample > 0) bitsPerSample = buffer.bitsPerSample;
		}
	}

	public static inline function fromBuffer(buffer:AudioBuffer):FlxSoundData
		return new FlxSoundData(buffer);

	/**
	 * 兼容 CNE：把资源 key 原样返回（CNE 会把它交给 `FlxG.sound.load()`）。
	 * `streamed` 被忽略 —— 统一库走标准加载路径，解码由 lime/openfl 负责。
	 */
	public static function fromAssetKey(key:String, ?streamed:Bool = true):String
		return key;
}
