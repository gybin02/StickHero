# StickHero iOS SpriteKit 改造进度

## 项目概述

将 Cocos Creator 实现的"棍子英雄"小游戏用 iOS SpriteKit (Swift) 重写。

### 原始游戏逻辑

- 玩家站在平台（柱子）上
- 长按屏幕：棍子从平台右侧垂直向上生长
- 松手：棍子顺时针旋转 90° 倒下搭桥
- 棍子长度刚好落在下一个平台范围内 → 成功，玩家跑过去
- 棍子太短或太长 → 棍子继续旋转掉落，玩家跟着掉下去，游戏结束
- 平台中心有红色"靶心"区域，棍子精确落在该区域内得 2 分，否则得 1 分

### 原始资源清单

| 资源 | 用途 |
|------|------|
| player1-6.png | 玩家跑步动画帧 |
| zhuzi1-3.png | 柱子/平台纹理（随机选取） |
| bg1.png | 背景图 |
| start1.png | 起始平台纹理 |
| grass1.png | 草地装饰 |
| stage.png | 舞台/地面纹理 |
| red.png | 靶心/奖励区域颜色 |
| blue.png, gray.png, deep_gray.png | 辅助颜色块 |
| perfect.png | "Perfect" 提示图 |
| plus1.png | "+1" 得分提示图 |
| gameover_01.png | 游戏结束界面背景 |

---

## 技术方案

| 项目 | 选型 |
|------|------|
| 语言 | Swift |
| 框架 | SpriteKit |
| 最低版本 | iOS 15.0 |
| 项目管理 | XcodeGen (project.yml) |
| 资源打包 | 图片直接放在 Resources/ 目录，XcodeGen 配置确保打包到 app bundle 根目录 |

---

## 分步实现计划

### Phase 1：项目骨架搭建

- [ ] 创建 iOS 项目目录结构
- [ ] 编写 `project.yml`（XcodeGen 配置）
- [ ] 配置 Resources 目录，确保资源打包后在 bundle 根目录可访问
- [ ] 复制所有图片资源到 Resources/
- [ ] 运行 `xcodegen generate` 生成 .xcodeproj
- [ ] 验证 build 产物中资源路径正确（无嵌套子目录）

### Phase 2：基础场景与游戏循环

- [ ] 创建 `GameScene.swift`（SKScene 子类）
- [ ] 实现背景渲染（bg1.png）
- [ ] 实现游戏状态机（idle / growing / rotating / running / falling / gameOver）
- [ ] 实现触摸事件处理（touchesBegan / touchesEnded）

### Phase 3：平台系统 (对应 LandFactory.js)

- [ ] 实现 `PillarNode` 类（平台节点，含上层纹理 + 靶心区域）
- [ ] 实现平台随机生成逻辑（宽度、间距随机）
- [ ] 实现平台滑动动画（成功后整体左移，新平台从右侧进入）
- [ ] 实现起始平台初始化

### Phase 4：棍子系统 (对应 Ladder.js)

- [ ] 实现 `StickNode` 类（矩形色块，锚点在底部）
- [ ] 实现长按生长动画（高度逐帧增加，有最大值限制）
- [ ] 实现松手后旋转 90° 动画（绕底部旋转）
- [ ] 实现长度判定逻辑（是否落在下一平台范围内）

### Phase 5：玩家系统 (对应 Player.js)

- [ ] 实现 `PlayerNode` 类（SKSpriteNode）
- [ ] 实现跑步帧动画（player1-6.png 循环播放）
- [ ] 实现水平移动（跑过棍子到达下一平台）
- [ ] 实现掉落动画（失败时向下坠落）
- [ ] 实现得分提示动画（perfect.png / plus1.png 上浮消失）

### Phase 6：计分与 UI (对应 Game.js)

- [ ] 实现分数 Label（SKLabelNode）
- [ ] 实现靶心判定加分逻辑（精确落点 +2，普通 +1）
- [ ] 实现分数累加与显示更新

### Phase 7：游戏结束与重开 (对应 Result.js)

- [ ] 实现 Game Over 界面（gameover_01.png + 分数显示）
- [ ] 实现点击重新开始（重新加载 GameScene）

### Phase 8：皮肤系统 (对应 Skin.js)

- [ ] 实现平台纹理随机选取（zhuzi1-3.png）

### Phase 9：收尾与优化

- [ ] 完整游戏流程测试
- [ ] 适配不同屏幕尺寸
- [ ] 编写 README.md

---

## 目录结构规划

```
StickHero/
├── project.yml              # XcodeGen 配置
├── README.md
├── progress.md
├── Sources/
│   ├── AppDelegate.swift
│   ├── GameViewController.swift
│   ├── GameScene.swift       # 主游戏场景
│   ├── PillarNode.swift      # 平台节点
│   ├── StickNode.swift       # 棍子节点
│   └── PlayerNode.swift      # 玩家节点
└── Resources/
    ├── player1.png ~ player6.png
    ├── zhuzi1.png ~ zhuzi3.png
    ├── bg1.png
    ├── start1.png
    ├── grass1.png
    ├── stage.png
    ├── red.png
    ├── blue.png
    ├── gray.png
    ├── deep_gray.png
    ├── perfect.png
    ├── plus1.png
    └── gameover_01.png
```

---

## XcodeGen 资源配置要点

```yaml
targets:
  StickHero:
    sources:
      - path: Sources
    resources:
      - path: Resources
        buildPhase: resources
```

关键：`Resources/` 下的文件不使用 folder reference，而是 group 方式引入，确保打包后资源在 app bundle 根目录可直接通过文件名访问（如 `Bundle.main.path(forResource: "player1", ofType: "png")`）。

---

## 核心逻辑映射

| Cocos 脚本 | SpriteKit 对应 | 说明 |
|------------|---------------|------|
| Game.js | GameScene.swift | 游戏主控制器、分数管理、结算 |
| Player.js | PlayerNode.swift | 玩家跑步/掉落/得分动画 |
| Ladder.js | StickNode.swift + GameScene 触摸逻辑 | 棍子生长/旋转/判定 |
| LandFactory.js | PillarNode.swift + GameScene 平台管理 | 平台生成/移动 |
| Skin.js | PillarNode 内部随机纹理 | 柱子纹理随机 |
| Result.js | GameScene 内 Game Over 覆盖层 | 结算界面 |

---

## 当前进度

- [x] Phase 1：项目骨架搭建
- [x] Phase 2：基础场景与游戏循环
- [x] Phase 3：平台系统
- [x] Phase 4：棍子系统
- [x] Phase 5：玩家系统
- [x] Phase 6：计分与 UI
- [x] Phase 7：游戏结束与重开
- [x] Phase 8：皮肤系统
- [x] Phase 9：收尾与优化（build 验证通过）
