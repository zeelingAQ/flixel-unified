# flixel-unified

V-Slice / Codename 双系统构建共用的一份 flixel。

- 基线：`FunkinCrew/flixel` @ `141f23c400c0508c76d5a09a143f5ce6790f8122`（V-Slice 0.8.7 用）
- 补齐：`CodenameCrew/cne-flixel` @ `cne` 分支里 CNE 游戏层真正依赖的类和信号

## 补了什么

| 文件 | 来源 | 说明 |
|---|---|---|
| `flixel/FlxLayer.hx` | cne-flixel | CNE 渲染层用到；旋转分支改用 `camera.angle`，不再依赖 cne 版的 `rotateSprite/_cosAngle` |
| `flixel/FlxTypes.hx` | cne-flixel | `ByteInt` / `ShortUInt` 等 typedef |
| `flixel/graphics/tile/FlxGraphicsShader.hx` | cne-flixel | CNE 7 处引用 |
| `flixel/animation/FlxAnimationController.hx` | 移植 | 新增 `onPlay`、`onFinishEnd` 两个信号，分别在 `play()` 和 `fireFinishCallback()` 里派发 |

`onFinishEnd` 与 cne-flixel 同签名 `(animName:String) -> Void`，CNE 的 `HealthIcon` 直接 `animation.onFinishEnd.add(...)` 可用。

## 刻意没收录：`FlxSoundData`

cne-flixel 的 `flixel/sound/FlxSoundData.hx` 依赖 **cne-lime 私有扩展** `AudioBuffer.fromDecoder()`，以及 `AudioBuffer.decoder` 字段、`AudioBuffer.load()`、`AudioDecoder.seekable()/bitsPerSample`。FunkinCrew 的 lime 没有这些，硬搬会在 lime 层编译失败。

处理方式：CNE 侧 15 处 `FlxSoundData.fromAssetKey(...)` 在适配时改成标准 `FlxG.sound.load(path)` / `FlxSound`。qt-rewired 不需要频谱分析，失去的只是流式音频，内存可承受。

如果在 CNE 侧确实要用频谱（AudioAnalyzer），那就得再建一个 `lime-unified`，把 cne-lime 的 `fromDecoder` 与 `decoder` 字段补进来。

## 没改什么

`FlxSprite`、`FlxCamera`、`FlxPoint`、`FlxSound` 等大差异文件保持 FunkinCrew 版本；V-Slice 的行为完全不变。CNE 侧靠逐个调用点适配，不靠改库。

## 用法

`hmm.json` 里把 flixel 的来源换成：

```json
{
  "name": "flixel",
  "type": "git",
  "ref": "<本库提交>",
  "url": "https://github.com/zeelingAQ/flixel-unified.git"
}
```

haxelib 名仍是 `flixel`，工程侧不用改 `project.hxp`。
