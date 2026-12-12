package flixel.sound;

/**
 * [CNE 兼容层] CNE（Codename Engine）用 `FlxSoundData.fromAssetKey(path)` 预先拿到「声音数据」
 * 再交给 `FlxG.sound.load()`。CNE 自家 fork 的 lime 里这个东西是解码后的 PCM 缓冲
 * （`data.buffer.data.buffer` / `channels` / `sampleRate` / `bitsPerSample`），
 * FunkinCrew 的 flixel/lime 没有这一层。
 *
 * 这里保留同一个类名与实例字段，让 CNE 侧的 `AudioAnalyzer` 等代码能通过类型检查：
 * - `fromAssetKey()` 仍然返回资源 key（String），交给 `FlxG.sound.load()` 走常规加载，能出声；
 * - 实例字段只作为类型占位，运行期不会真的被创建（`FlxSound.data` 恒为 null），
 *   CNE 侧读取这些字段的入口（`AudioAnalyzer`）已全部做了判空降级。
 * 代价：失去 CNE 的预解码与真实频谱，波形/频谱可视化退化为合成值。
 */
class FlxSoundData
{
	public var channels(default, null):Int = 2;
	public var sampleRate(default, null):Int = 44100;
	public var bitsPerSample(default, null):Int = 16;
	public var buffer(default, null):Dynamic = null;
	public var isDestroyed(default, null):Bool = true;
	public var byteRate(get, never):Int;

	inline function get_byteRate():Int
		return (bitsPerSample >> 3) * channels;

	public function new() {}

	/**
	 * 兼容 CNE：把资源 key 原样返回（调用方随后会交给 `FlxG.sound.load()`）。
	 * `streamed` 被忽略 —— 统一库不支持 CNE 那种"预解码但按流式播放"的混合模式。
	 */
	public static function fromAssetKey(key:String, ?streamed:Bool = true):String
		return key;
}
