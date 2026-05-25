# StickHero iOS

用 SpriteKit (Swift) 重写的"棍子英雄"小游戏。

## 游戏玩法

1. 长按屏幕 → 棍子从当前平台右侧向上生长
2. 松手 → 棍子旋转 90° 倒下搭桥
3. 棍子落在下一个平台上 → 玩家跑过去，得 1 分
4. 棍子精确落在平台中心红色区域 → 得 2 分（Perfect!）
5. 棍子太短或太长 → 玩家掉落，游戏结束

## 环境要求

- macOS + Xcode 15+
- iOS 15.0+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## 快速开始

```bash
# 1. 生成 Xcode 项目
cd StickHero
xcodegen generate

# 2. 打开项目
open StickHero.xcodeproj

# 3. 选择模拟器或真机，运行
```

## 项目结构

```
StickHero/
├── project.yml              # XcodeGen 配置
├── Sources/
│   ├── AppDelegate.swift
│   ├── GameViewController.swift
│   ├── GameScene.swift       # 主游戏场景 & 状态机
│   ├── PillarNode.swift      # 平台节点
│   ├── StickNode.swift       # 棍子节点
│   └── PlayerNode.swift      # 玩家节点
└── Resources/
    ├── player1~6.png         # 玩家跑步动画帧
    ├── zhuzi1~3.png          # 柱子纹理
    ├── bg1.png               # 背景
    ├── perfect.png           # Perfect 提示
    ├── plus1.png             # +1 提示
    └── gameover_01.png       # 结束界面
```

## 资源打包说明

XcodeGen 配置中 `Resources/` 目录下的文件以 group 方式引入（非 folder reference），确保打包后所有图片在 app bundle 根目录可直接访问：

```swift
let texture = SKTexture(imageNamed: "player1")
```

## 改造进度

详见 [progress.md](./progress.md)。
