<a id="top"></a>

<div align="center">

# 🌌 Parallel Me｜平行宇宙的我

**One command. Two worlds. Opposite consequences.**

[![Swift](https://img.shields.io/badge/Swift-FA7343?style=for-the-badge&logo=swift&logoColor=white)](https://www.swift.org/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-0D96F6?style=for-the-badge&logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![Observation](https://img.shields.io/badge/Observation-Framework-6C63FF?style=for-the-badge)](https://developer.apple.com/documentation/observation)
[![AVFAudio](https://img.shields.io/badge/Audio-AVFAudio-EC4899?style=for-the-badge)](https://developer.apple.com/documentation/avfaudio)

[🇬🇧 English](#english) · [🇹🇼 繁體中文](#traditional-chinese)

</div>

---

<a id="english"></a>

## 🇬🇧 English

### 🎮 About the Game

**Parallel Me** is a strategy puzzle game built with SwiftUI. One set of directional controls moves two characters across parallel universes at the same time.

Vertical movement is shared, but horizontal movement is mirrored: when Universe A moves left, Universe B moves right. Each universe has a different obstacle layout, so every input may create two different outcomes. Guide both characters to their exits to clear the level.

### ✨ Features

- 🧩 Five freely selectable levels, progressing from easy to hard
- ↔️ Synchronized controls with mirrored horizontal movement
- 🧱 Different board sizes and obstacle layouts
- ⏱️ Two-minute timer for every level
- 💡 A dedicated strategy tip for each puzzle
- 🪄 Slow, step-by-step automatic solution available at any time
- 🔁 Replay, next-level navigation, and free level selection
- 🎓 Built-in tutorial and game rules
- 🏆 Percentage-based scoring and best-score ranking
- 🎉 Optional full-screen completion celebration
- 🎵 Looping `Mechanical Runner` background music
- 🔊 Movement, collision, and completion sound effects
- ⚙️ Persistent settings powered by Observation and `UserDefaults`

### 🕹️ How to Play

Use the on-screen direction buttons or keyboard arrow keys:

| Input | Universe A | Universe B |
|---|---|---|
| `↑` | Up | Up |
| `↓` | Down | Down |
| `←` | Left | Right |
| `→` | Right | Left |

If a character hits a boundary or obstacle, it stays in place while the other character may continue moving. Use this difference to adjust their positions independently.

### 🧠 Game Flow

```text
Choose a level
      ↓
Control both universes
      ↓
Use obstacles to separate movement
      ↓
Reach both exits
      ↓
Calculate score and save the best result
```

### 🛠️ Technical Highlights

- **SwiftUI** builds the responsive game boards, controls, sheets, and completion overlay.
- **Observation framework** uses `@Observable`, `@Environment`, and `@Bindable` for shared settings.
- **Swift Concurrency** uses `.task` and `Task.sleep` for the timer and automatic solution playback.
- **AVFAudio** provides looping background music and generated operation sound effects.
- **UserDefaults** keeps player settings and best scores between launches.
- **Animations** use `withAnimation`, transitions, and spring-like `snappy` motion.

### 🗂️ Project Structure

```text
App7/
├── MyApp.swift                 # App entry point and environment injection
├── ContentView.swift           # Game UI, levels, scoring, tutorial, and records
├── GameSettings.swift          # @Observable shared settings model
├── GameAudioController.swift   # Background music and sound effects
├── Mechanical_Runner.mp3       # Looping background music
└── Assets.xcassets             # App assets
```

### 🚀 Run the Project

1. Open the project in Xcode.
2. Select an available Apple platform destination.
3. Build and run with `⌘R`.
4. Choose any of the five levels and start solving.

> Automatic solutions are demonstrations and do not update ranking scores.

<div align="right">

[⬆️ Back to top](#top)

</div>

---

<a id="traditional-chinese"></a>

## 🇹🇼 中文版

### 🎮 遊戲簡介

**《平行宇宙的我 Parallel Me》**是一款使用 SwiftUI 開發的策略解謎遊戲。玩家透過同一組方向鍵，同時控制兩個平行宇宙中的角色。

兩個角色的上下移動方向相同，但左右方向相反：宇宙 A 向左移動時，宇宙 B 會向右移動。由於兩個世界具有不同的障礙配置，相同操作可能產生完全不同的結果。玩家必須善用障礙物調整角色位置，讓兩位角色都抵達各自的出口。

### ✨ 主要功能

- 🧩 五個由易到難的關卡，並可自由選擇
- ↔️ 雙角色同步控制，左右方向互相反轉
- 🧱 不同大小的棋盤與障礙物配置
- ⏱️ 每關兩分鐘挑戰時間
- 💡 每個關卡提供專屬解題技巧
- 🪄 隨時可觀看慢速、逐步的自動解答
- 🔁 支援重玩、前往下一關及自由選關
- 🎓 內建遊戲教學與規則說明
- 🏆 百分比分數與最佳成績排行榜
- 🎉 可自由開關中央大型過關動畫
- 🎵 循環播放 `Mechanical Runner` 背景音樂
- 🔊 角色移動、碰撞及完成關卡音效
- ⚙️ 使用 Observation 與 `UserDefaults` 保存設定

### 🕹️ 操作方式

玩家可以使用畫面方向按鈕或鍵盤方向鍵：

| 操作 | 宇宙 A | 宇宙 B |
|---|---|---|
| `↑` | 向上 | 向上 |
| `↓` | 向下 | 向下 |
| `←` | 向左 | 向右 |
| `→` | 向右 | 向左 |

角色撞到邊界或障礙物時會停留在原位，另一個角色則可能繼續移動。玩家可以利用這項特性，分別調整兩位角色的位置。

### 🧠 遊戲流程

```text
選擇關卡
    ↓
同步控制兩個宇宙
    ↓
利用障礙物錯開移動
    ↓
讓兩位角色抵達出口
    ↓
計算分數並保存最佳成績
```

### 🛠️ 技術重點

- **SwiftUI**：建立響應式棋盤、控制按鈕、功能頁面與過關畫面。
- **Observation framework**：使用 `@Observable`、`@Environment` 與 `@Bindable` 管理共享設定。
- **Swift Concurrency**：使用 `.task` 與 `Task.sleep` 實作倒數及自動解答。
- **AVFAudio**：循環播放背景音樂並提供操作音效。
- **UserDefaults**：保存玩家設定及各關卡最佳成績。
- **SwiftUI Animation**：使用 `withAnimation`、transition 與 `snappy` 動畫。

### 🗂️ 專案結構

```text
App7/
├── MyApp.swift                 # App 進入點與 environment 注入
├── ContentView.swift           # 遊戲介面、關卡、計分、教學與成績
├── GameSettings.swift          # @Observable 共享設定模型
├── GameAudioController.swift   # 背景音樂與操作音效
├── Mechanical_Runner.mp3       # 循環播放的背景音樂
└── Assets.xcassets             # App 圖像資源
```

### 🚀 執行方式

1. 使用 Xcode 開啟專案。
2. 選擇可用的 Apple 平台執行目標。
3. 按下 `⌘R` 建置並執行。
4. 自由選擇五個關卡中的任一關開始挑戰。

> 自動解答僅供示範，觀看後不會更新排行榜成績。

<div align="right">

[⬆️ 回到頂端](#top)

</div>
