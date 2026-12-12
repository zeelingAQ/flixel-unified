# flixel-unified

V-Slice / Codename 双系统构建共用的一份 flixel。

- 基线：`FunkinCrew/flixel` @ `141f23c400c0508c76d5a09a143f5ce6790f8122`（V-Slice 0.8.7 用）
- 补齐：`CodenameCrew/cne-flixel` @ `cne` 分支里 CNE 游戏层真正依赖的类和信号

## 补了什么

| 文件 | 来源 | 说明 |
|---|---|---|
| `flixel/sound/FlxSoundData.hx` | cne-flixel | CNE 源码 15 处引用 |
| `flixel/FlxLayer.hx` | cne-flixel | CNE 渲染层用到 |
| `flixel/FlxTypes.hx` | cne-flixel | `ByteInt` / `ShortUInt` 等 typedef |
| `flixel/graphics/tile/FlxGraphicsShader.hx` | cne-flixel | CNE 7 处引用 |
| `flixel/animation/FlxAnimationController.hx` | 移植 | 新增 `onPlay`、`onFinishEnd` 两个信号，并在 `play()` / `fireFinishCallback()` 里派发 |

`onFinishEnd` 与 cne-flixel 同签名 `(animName:String) -> Void`，CNE 的 `HealthIcon` 直接 `animation.onFinishEnd.add(...)` 可用。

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
