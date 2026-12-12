# flixel-unified（V-Slice × CNE 共用的 flixel）

## 基线
**FunkinCrew/flixel @ 141f23c400c0508c76d5a09a143f5ce6790f8122** —— 即 V-Slice 0.8.7 的 `hmm.json` 所 pin 的版本。
> 第一版曾误用 flixel 的更新提交（93fb158，含 `Context3DBlendTarget`），而 openfl 仍 pin 在 74a5190（无该类），导致 Windows 构建 `Compile` 直接报
> `C:/w/libs/flixel/git/flixel/graphics/tile/FlxDrawBaseItem.hx:7: Type not found : openfl.display3D.Context3DBlendTarget`。
> 结论：统一库必须钉在 141f23c，与 openfl/lime 的 pin 严格同代。

## 相对 141f23c 只做了 3 处改动
| 文件 | 改动 | 用途 |
|---|---|---|
| `flixel/FlxLayer.hx` | 新增（从 cne-flixel 移植并适配 141 的 API：无 wrapMode/depthCompareMode/culling，`_headTiles` 用 `FlxDrawQuadsItem`） | CNE 的图层绘制 |
| `flixel/FlxTypes.hx` | 新增（`ByteInt/ByteUInt/ShortInt/ShortUInt` typedef） | CNE 源码引用 |
| `flixel/animation/FlxAnimationController.hx` | 新增 `onPlay`、`onFinishEnd` 两个信号（`play()` 与 `fireFinishCallback()` 里 dispatch） | CNE 角色/图标的动画回调 |

## 刻意不做的
- **不改 `FlxGraphicsShader`**：141f23c 自带该类，CNE 若需要更多 uniform 应在 CNE 侧适配，不动 V-Slice 的着色器。
- **不收录 `FlxSoundData`**：它依赖 cne-lime 的私有扩展（`AudioBuffer.fromDecoder` / `decoder` / `load()` / `AudioDecoder.seekable()`），FunkinCrew lime 没有；CNE 侧改用 `FlxG.sound.load`。
- **不保留官方 CI**：HaxeFlixel 的 `ci.yml` 装 haxelib 官方 openfl/lime，与本 fork 不匹配，必然全红，已删除。

## 用法
引擎 `hmm.json` 里把 flixel 条目改成：
```json
{"name":"flixel","type":"git","url":"https://github.com/zeelingAQ/flixel-unified.git","ref":"<本库 commit>"}
```
