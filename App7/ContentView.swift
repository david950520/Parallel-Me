import SwiftUI

struct ContentView: View {
    @Environment(GameSettings.self) private var settings
    @State private var levelIndex = 0
    @State private var game = ParallelGame(level: LevelDefinition.levels[0])
    @State private var remainingSeconds = 120
    @State private var roundID = UUID()
    @State private var isShowingSolution = false
    @State private var usedAutomaticSolution = false
    @State private var solutionTask: Task<Void, Never>?
    @State private var activeSheet: GameSheet?
    @State private var moveCount = 0
    @State private var lastScore: Int?
    @State private var bestScores = ScoreStore.load()
    @State private var showCompletionOverlay = false

    private var level: LevelDefinition {
        LevelDefinition.levels[levelIndex]
    }

    var body: some View {
        ZStack {
            Color(red: 0.045, green: 0.05, blue: 0.12)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    header
                    mainContent
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
                .frame(maxWidth: 1240)
                .frame(maxWidth: .infinity)
            }

            if game.isComplete && showCompletionOverlay {
                completionOverlay
                    .transition(
                        .scale(scale: 0.72).combined(with: .opacity)
                    )
                    .zIndex(10)
            }
        }
        .foregroundStyle(.white)
        .animation(
            .snappy(duration: 0.5, extraBounce: 0.18),
            value: showCompletionOverlay
        )
        .sheet(item: $activeSheet, onDismiss: restartTimerAfterSheet) { sheet in
            switch sheet {
            case .settings:
                GameSettingsView()
            case .tutorial:
                TutorialView()
            case .records:
                RecordsView(scores: bestScores)
            }
        }
        .task(id: roundID) {
            while !Task.isCancelled,
                  remainingSeconds > 0,
                  !game.isComplete,
                  !isShowingSolution {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, !game.isComplete, !isShowingSolution else { return }
                remainingSeconds -= 1
            }
        }
        .task(id: settings.musicEnabled) {
            GameAudioController.shared.setMusicEnabled(settings.musicEnabled)
        }
    }

    private var completionOverlay: some View {
        ZStack {
            Color.black.opacity(0.76)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(Color.mint.opacity(0.16))
                        .frame(width: 128, height: 128)
                        .blur(radius: 8)

                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.mint, .cyan, .yellow],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 4
                        )
                        .frame(width: 104, height: 104)

                    Image(systemName: levelIndex == LevelDefinition.levels.count - 1
                          ? "trophy.fill"
                          : "sparkles")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .mint],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .symbolEffect(
                            .bounce,
                            value: showCompletionOverlay
                        )
                }
                .accessibilityHidden(true)

                VStack(spacing: 7) {
                    Text(levelIndex == LevelDefinition.levels.count - 1
                         ? "五關全破！"
                         : "恭喜過關！")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .mint],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text("你完成了第 \(levelIndex + 1) 關・\(level.difficulty)")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.78))
                }

                if let lastScore {
                    HStack(spacing: 8) {
                        Image(systemName: "chart.bar.fill")
                        Text("本次成績 \(lastScore)%")
                    }
                    .font(.title2.bold())
                    .foregroundStyle(.yellow)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(.yellow.opacity(0.12), in: Capsule())
                } else if usedAutomaticSolution {
                    Label("自動解答示範完成", systemImage: "wand.and.stars")
                        .font(.headline)
                        .foregroundStyle(.mint)
                }

                HStack(spacing: 12) {
                    Button("重玩本關", systemImage: "arrow.counterclockwise") {
                        startLevel(levelIndex)
                    }
                    .buttonStyle(.bordered)

                    if levelIndex < LevelDefinition.levels.count - 1 {
                        Button("前往下一關", systemImage: "arrow.right") {
                            startLevel(levelIndex + 1)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.mint)
                    } else {
                        Button("再玩一次", systemImage: "arrow.counterclockwise") {
                            startLevel(0)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.mint)
                    }
                }
                .controlSize(.large)
            }
            .padding(.horizontal, 44)
            .padding(.vertical, 38)
            .frame(maxWidth: 560)
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(Color(red: 0.08, green: 0.09, blue: 0.18))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 32)
                    .stroke(
                        LinearGradient(
                            colors: [.mint.opacity(0.9), .cyan.opacity(0.5), .purple.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
            }
            .shadow(color: .mint.opacity(0.28), radius: 36)
            .padding(24)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("恭喜完成第 \(levelIndex + 1) 關")
    }

    private var header: some View {
        VStack(spacing: 10) {
            Text("P A R A L L E L   M E")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color(red: 0.84, green: 0.84, blue: 0.95))

            HStack(spacing: 10) {
                Button("教學", systemImage: "book.fill") {
                    activeSheet = .tutorial
                }
                Button("成績", systemImage: "chart.bar.fill") {
                    activeSheet = .records
                }
                Button("設定", systemImage: "gearshape.fill") {
                    activeSheet = .settings
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            HStack(spacing: 8) {
                Text("第 \(levelIndex + 1) 關")
                    .font(.headline)
                Text(level.difficulty)
                    .font(.caption.bold())
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(.white.opacity(0.1), in: Capsule())
            }

            VStack(spacing: 6) {
                Text("選擇關卡")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    ForEach(LevelDefinition.levels) { item in
                        Button {
                            startLevel(item.id)
                        } label: {
                            Text("\(item.id + 1)")
                                .font(.subheadline.bold())
                                .foregroundStyle(
                                    item.id == levelIndex
                                        ? Color(red: 0.045, green: 0.05, blue: 0.12)
                                        : Color.white
                                )
                                .frame(width: 38, height: 32)
                                .background(
                                    item.id == levelIndex
                                        ? Color.mint
                                        : Color.white.opacity(0.12),
                                    in: Capsule()
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("選擇第 \(item.id + 1) 關")
                        .accessibilityAddTraits(item.id == levelIndex ? .isSelected : [])
                    }
                }
            }

            Text(timeText)
                .font(.system(size: 58, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())

            Text("\(level.gridSize) × \(level.gridSize) 棋盤・左右反轉")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    private var mainContent: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 28) {
                VStack(spacing: 18) {
                    gameBoards
                    controls
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 20) {
                    strategyTip
                    status
                }
                .frame(width: 300)
                .padding(.top, 8)
            }
            .frame(minWidth: 1050)

            VStack(spacing: 24) {
                gameBoards
                controls
                strategyTip
                status
            }
        }
    }

    private var gameBoards: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 24) {
                boardA
                boardB
            }

            VStack(spacing: 24) {
                boardA
                boardB
            }
        }
    }

    private var boardA: some View {
        UniverseBoard(
            title: "宇宙 A",
            accent: .cyan,
            playerColor: Color(red: 0.27, green: 0.8, blue: 1),
            gridSize: level.gridSize,
            points: level.points,
            player: game.playerA,
            goal: level.goalA,
            obstacles: level.obstaclesA
        )
    }

    private var boardB: some View {
        UniverseBoard(
            title: "宇宙 B",
            accent: Color(red: 0.94, green: 0.5, blue: 0.96),
            playerColor: Color(red: 0.88, green: 0.43, blue: 0.96),
            gridSize: level.gridSize,
            points: level.points,
            player: game.playerB,
            goal: level.goalB,
            obstacles: level.obstaclesB
        )
    }

    private var controls: some View {
        VStack(spacing: 12) {
            Button {
                move(.up)
            } label: {
                DirectionKey(symbol: "arrow.up")
            }
            .keyboardShortcut(.upArrow, modifiers: [])

            HStack(spacing: 12) {
                Button {
                    move(.left)
                } label: {
                    DirectionKey(symbol: "arrow.left")
                }
                .keyboardShortcut(.leftArrow, modifiers: [])

                Button {
                    move(.down)
                } label: {
                    DirectionKey(symbol: "arrow.down")
                }
                .keyboardShortcut(.downArrow, modifiers: [])

                Button {
                    move(.right)
                } label: {
                    DirectionKey(symbol: "arrow.right")
                }
                .keyboardShortcut(.rightArrow, modifiers: [])
            }

            Text("同步控制")
                .font(.headline)
                .foregroundStyle(Color(red: 0.76, green: 0.76, blue: 0.87))
        }
        .buttonStyle(.plain)
        .disabled(game.isComplete || remainingSeconds == 0 || isShowingSolution)
    }

    private var strategyTip: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.max.fill")
                .foregroundStyle(.yellow)

            VStack(alignment: .leading, spacing: 5) {
                Text("解題技巧")
                    .font(.headline)
                Text(level.tip)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: 620, alignment: .leading)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    private var status: some View {
        if game.isComplete {
            VStack(spacing: 12) {
                Label(
                    usedAutomaticSolution ? "自動解答示範完成！" : "第 \(levelIndex + 1) 關完成！",
                    systemImage: usedAutomaticSolution ? "checkmark.circle.fill" : "sparkles"
                )
                .font(.title2.bold())
                .foregroundStyle(.mint)
                .scaleEffect(game.isComplete && settings.completionAnimationEnabled ? 1.05 : 1)

                if let lastScore {
                    Text("本次成績：\(lastScore)%")
                        .font(.headline)
                        .foregroundStyle(.yellow)
                }

                if levelIndex < LevelDefinition.levels.count - 1 {
                    Button("前往下一關", systemImage: "arrow.right") {
                        startLevel(levelIndex + 1)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.mint)
                } else {
                    Label("恭喜完成全部五關！", systemImage: "trophy.fill")
                        .font(.headline)
                        .foregroundStyle(.yellow)
                    Button("從第一關再玩一次", systemImage: "arrow.counterclockwise") {
                        startLevel(0)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.mint)
                }

                resetButton
            }
            .transition(.scale.combined(with: .opacity))
        } else if isShowingSolution {
            Label("正在慢速示範第 \(levelIndex + 1) 關的最短解法…", systemImage: "wand.and.stars")
                .font(.headline)
                .foregroundStyle(.mint)
        } else {
            VStack(spacing: 12) {
                if remainingSeconds == 0 {
                    Text("時間到！需要看看解法嗎？")
                        .font(.headline)
                } else {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.left.and.right")
                            .foregroundStyle(.yellow)
                        Text("宇宙 B 的左右方向與宇宙 A 相反。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                automaticSolutionButton
            }
        }
    }

    private var automaticSolutionButton: some View {
        Button("觀看自動解答", systemImage: "play.fill") {
            solutionTask?.cancel()
            solutionTask = Task {
                await showAutomaticSolution()
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(.mint)
    }

    private var resetButton: some View {
        Button("重玩本關", systemImage: "arrow.counterclockwise") {
            startLevel(levelIndex)
        }
        .buttonStyle(.bordered)
        .tint(.white)
    }

    private var timeText: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func restartTimerAfterSheet() {
        guard !game.isComplete else { return }
        remainingSeconds = 120
        roundID = UUID()
    }

    private func move(_ direction: MoveDirection) {
        guard remainingSeconds > 0, !isShowingSolution else { return }

        let previousPlayerA = game.playerA
        let previousPlayerB = game.playerB
        moveCount += 1
        withAnimation(.snappy(duration: 0.22)) {
            game.move(direction)
        }

        if game.isComplete {
            GameAudioController.shared.playCompletion(isEnabled: settings.soundEffectsEnabled)
            recordScore()
        } else if game.playerA == previousPlayerA || game.playerB == previousPlayerB {
            GameAudioController.shared.playCollision(isEnabled: settings.soundEffectsEnabled)
        } else {
            GameAudioController.shared.playMove(isEnabled: settings.soundEffectsEnabled)
        }
    }

    private func startLevel(_ index: Int) {
        solutionTask?.cancel()
        solutionTask = nil

        withAnimation(.snappy) {
            levelIndex = index
            game = ParallelGame(level: LevelDefinition.levels[index])
            remainingSeconds = 120
            isShowingSolution = false
            usedAutomaticSolution = false
            moveCount = 0
            lastScore = nil
            showCompletionOverlay = false
            roundID = UUID()
        }
    }

    private func recordScore() {
        let parMoves = [9, 15, 17, 21, 27][levelIndex]
        let efficiency = min(1, Double(parMoves) / Double(max(moveCount, parMoves)))
        let timeRatio = Double(remainingSeconds) / 120
        let score = Int((efficiency * 70 + timeRatio * 30).rounded())

        lastScore = score
        showCompletionOverlay = settings.completionAnimationEnabled

        if score > bestScores[levelIndex] {
            bestScores[levelIndex] = score
            ScoreStore.save(bestScores)
        }
    }

    private func showAutomaticSolution() async {
        guard let directions = game.shortestSolution() else { return }

        isShowingSolution = true
        usedAutomaticSolution = true
        roundID = UUID()

        for direction in directions {
            guard !Task.isCancelled else { return }
            try? await Task.sleep(for: .milliseconds(900))
            guard !Task.isCancelled else { return }

            let previousPlayerA = game.playerA
            let previousPlayerB = game.playerB
            withAnimation(.snappy(duration: 0.3)) {
                game.move(direction)
            }

            if game.isComplete {
                GameAudioController.shared.playCompletion(isEnabled: settings.soundEffectsEnabled)
            } else if game.playerA == previousPlayerA || game.playerB == previousPlayerB {
                GameAudioController.shared.playCollision(isEnabled: settings.soundEffectsEnabled)
            } else {
                GameAudioController.shared.playMove(isEnabled: settings.soundEffectsEnabled)
            }
        }

        isShowingSolution = false
        showCompletionOverlay = settings.completionAnimationEnabled
    }
}

private enum GameSheet: String, Identifiable {
    case settings
    case tutorial
    case records

    var id: String { rawValue }
}

private enum ScoreStore {
    private static let key = "parallelMeBestScores"

    static func load() -> [Int] {
        let saved = UserDefaults.standard.array(forKey: key) as? [Int] ?? []
        return (0..<5).map { index in
            saved.indices.contains(index) ? saved[index] : 0
        }
    }

    static func save(_ scores: [Int]) {
        UserDefaults.standard.set(scores, forKey: key)
    }
}

private struct GameSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(GameSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            ZStack {
                Color.secondary.opacity(0.06)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        SettingsCard(title: "遊戲體驗", systemImage: "gamecontroller.fill") {
                            SettingsToggleRow(
                                title: "大型過關動畫",
                                systemImage: "sparkles",
                                tint: .mint,
                                isOn: $settings.completionAnimationEnabled
                            )

                            Divider()

                            SettingsToggleRow(
                                title: "操作音效",
                                systemImage: "speaker.wave.2.fill",
                                tint: .cyan,
                                isOn: $settings.soundEffectsEnabled
                            )
                        }

                        SettingsCard(title: "背景音樂", systemImage: "music.note") {
                            SettingsToggleRow(
                                title: "Mechanical Runner",
                                systemImage: "repeat",
                                tint: .purple,
                                isOn: $settings.musicEnabled
                            )
                        }

                        SettingsCard(title: "遊戲規則", systemImage: "list.bullet.clipboard.fill") {
                            SettingsRuleRow(
                                title: "每關時間",
                                value: "2 分鐘",
                                systemImage: "timer"
                            )

                            Divider()

                            SettingsRuleRow(
                                title: "自動解答",
                                value: "不計入排行榜",
                                systemImage: "wand.and.stars"
                            )
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("遊戲設定")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
        .frame(minWidth: 520, minHeight: 560)
    }
}

private struct SettingsCard<Content: View>: View {
    let title: LocalizedStringKey
    let systemImage: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(.secondary)

            VStack(spacing: 0) {
                content
            }
            .padding(.horizontal, 18)
            .background(.background, in: RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(.secondary.opacity(0.14))
            }
            .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
        }
    }
}

private struct SettingsToggleRow: View {
    let title: LocalizedStringKey
    let systemImage: String
    let tint: Color
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))

            Text(title)
                .font(.body.weight(.medium))

            Spacer(minLength: 16)

            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .tint(tint)
        }
        .padding(.vertical, 14)
    }
}

private struct SettingsRuleRow: View {
    let title: LocalizedStringKey
    let value: LocalizedStringKey
    let systemImage: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(.orange)
                .frame(width: 34, height: 34)
                .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))

            Text(title)
                .font(.body.weight(.medium))

            Spacer(minLength: 16)

            Text(value)
                .font(.body.weight(.semibold))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 14)
    }
}

private struct TutorialView: View {
    @Environment(\.dismiss) private var dismiss

    private let steps: [(icon: String, title: LocalizedStringResource, detail: LocalizedStringResource)] = [
        ("person.2.fill", "同步控制", "每次按下方向鍵，兩個宇宙的角色會同時行動。"),
        ("arrow.left.and.right", "左右反轉", "宇宙 A 向左時，宇宙 B 會向右；上下方向相同。"),
        ("square.grid.3x3.fill", "利用障礙", "撞到邊界或障礙的角色會停住，可趁機單獨調整另一位。"),
        ("flag.fill", "過關條件", "兩位角色都抵達各自的綠色旗幟才算完成。")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: step.icon)
                                .font(.title2)
                                .foregroundStyle(.mint)
                                .frame(width: 42, height: 42)
                                .background(.mint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                            VStack(alignment: .leading, spacing: 5) {
                                Text("第 \(index + 1) 步・\(step.title)")
                                    .font(.headline)
                                Text(step.detail)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()
                        }
                        .padding(16)
                        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding()
            }
            .navigationTitle("遊戲教學")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("開始遊戲") {
                        dismiss()
                    }
                }
            }
        }
        .frame(minWidth: 460, minHeight: 520)
    }
}

private struct RecordsView: View {
    @Environment(\.dismiss) private var dismiss
    let scores: [Int]

    private var ranking: [(level: Int, score: Int)] {
        scores.enumerated()
            .map { (level: $0.offset, score: $0.element) }
            .sorted {
                if $0.score == $1.score { return $0.level < $1.level }
                return $0.score > $1.score
            }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("百分比分數排行榜") {
                    ForEach(Array(ranking.enumerated()), id: \.element.level) { rank, result in
                        HStack(spacing: 14) {
                            Text("#\(rank + 1)")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(rank == 0 && result.score > 0 ? .yellow : .secondary)
                                .frame(width: 38)

                            VStack(alignment: .leading, spacing: 3) {
                                Text("第 \(result.level + 1) 關")
                                    .font(.headline)
                                Text(LevelDefinition.levels[result.level].difficulty)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(result.score > 0 ? "\(result.score)%" : "尚無成績")
                                .font(.title3.bold())
                                .foregroundStyle(result.score > 0 ? .mint : .secondary)
                        }
                        .padding(.vertical, 6)
                    }
                }

                Section {
                    Text("分數由移動效率與剩餘時間計算；使用自動解答不會更新紀錄。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("遊戲成績")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
        .frame(minWidth: 460, minHeight: 480)
    }
}

private struct UniverseBoard: View {
    let title: LocalizedStringKey
    let accent: Color
    let playerColor: Color
    let gridSize: Int
    let points: [GridPoint]
    let player: GridPoint
    let goal: GridPoint
    let obstacles: Set<GridPoint>

    var body: some View {
        let spacing = gridSize >= 6 ? 5.0 : 7.0
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: spacing),
            count: gridSize
        )

        VStack(spacing: 12) {
            LazyVGrid(columns: columns, spacing: spacing) {
                ForEach(points) { point in
                    CellView(
                        isObstacle: obstacles.contains(point),
                        isGoal: point == goal,
                        isPlayer: point == player,
                        accent: accent,
                        playerColor: playerColor,
                        compact: gridSize >= 6
                    )
                    .aspectRatio(1, contentMode: .fit)
                }
            }
            .padding(gridSize >= 6 ? 10 : 14)
            .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(accent.opacity(0.65), lineWidth: 3)
            }

            Text(title)
                .font(.title2.bold())
                .foregroundStyle(accent)
        }
        .frame(maxWidth: 430)
        .accessibilityElement(children: .contain)
    }
}

private struct CellView: View {
    let isObstacle: Bool
    let isGoal: Bool
    let isPlayer: Bool
    let accent: Color
    let playerColor: Color
    let compact: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: compact ? 7 : 10)
                .fill(isObstacle ? accent.opacity(0.46) : accent.opacity(0.13))

            if isGoal {
                RoundedRectangle(cornerRadius: compact ? 7 : 10)
                    .stroke(Color.mint, lineWidth: compact ? 2 : 3)
                Image(systemName: "flag.fill")
                    .font(compact ? .caption : .title2)
                    .foregroundStyle(.mint)
            }

            if isPlayer {
                Circle()
                    .fill(playerColor)
                    .padding(compact ? 6 : 10)
                    .overlay {
                        HStack(spacing: compact ? 4 : 7) {
                            Circle()
                            Circle()
                        }
                        .foregroundStyle(Color(red: 0.04, green: 0.05, blue: 0.12))
                        .frame(width: compact ? 15 : 24)
                    }
                    .shadow(color: playerColor.opacity(0.45), radius: 8)
            }
        }
        .accessibilityLabel(accessibilityDescription)
    }

    private var accessibilityDescription: String {
        if isPlayer && isGoal { return "角色已抵達出口" }
        if isPlayer { return "角色" }
        if isGoal { return "出口" }
        if isObstacle { return "障礙物" }
        return "空格"
    }
}

private struct DirectionKey: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.title2.bold())
            .frame(width: 54, height: 46)
            .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 13))
            .overlay {
                RoundedRectangle(cornerRadius: 13)
                    .stroke(.white.opacity(0.14))
            }
            .contentShape(Rectangle())
    }
}

private struct ParallelGame: Hashable {
    let level: LevelDefinition
    var playerA: GridPoint
    var playerB: GridPoint

    init(level: LevelDefinition) {
        self.level = level
        playerA = level.startA
        playerB = level.startB
    }

    var isComplete: Bool {
        playerA == level.goalA && playerB == level.goalB
    }

    static func == (lhs: ParallelGame, rhs: ParallelGame) -> Bool {
        lhs.level.id == rhs.level.id
            && lhs.playerA == rhs.playerA
            && lhs.playerB == rhs.playerB
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(level.id)
        hasher.combine(playerA)
        hasher.combine(playerB)
    }

    mutating func move(_ direction: MoveDirection) {
        playerA = destination(
            from: playerA,
            direction: direction,
            mirrored: false,
            obstacles: level.obstaclesA
        )
        playerB = destination(
            from: playerB,
            direction: direction,
            mirrored: true,
            obstacles: level.obstaclesB
        )
    }

    func shortestSolution() -> [MoveDirection]? {
        if isComplete { return [] }

        var queue = [self]
        var queueIndex = 0
        var visited: Set<ParallelGame> = [self]
        var previous: [ParallelGame: (state: ParallelGame, move: MoveDirection)] = [:]

        while queueIndex < queue.count {
            let current = queue[queueIndex]
            queueIndex += 1

            for direction in MoveDirection.allCases {
                var next = current
                next.move(direction)

                guard next != current, visited.insert(next).inserted else { continue }
                previous[next] = (current, direction)

                if next.isComplete {
                    return Self.reconstructPath(to: next, using: previous)
                }

                queue.append(next)
            }
        }

        return nil
    }

    private static func reconstructPath(
        to destination: ParallelGame,
        using previous: [ParallelGame: (state: ParallelGame, move: MoveDirection)]
    ) -> [MoveDirection] {
        var path: [MoveDirection] = []
        var current = destination

        while let step = previous[current] {
            path.append(step.move)
            current = step.state
        }

        return path.reversed()
    }

    private func destination(
        from point: GridPoint,
        direction: MoveDirection,
        mirrored: Bool,
        obstacles: Set<GridPoint>
    ) -> GridPoint {
        let horizontalStep = mirrored ? -direction.columnStep : direction.columnStep
        let candidate = GridPoint(
            row: point.row + direction.rowStep,
            column: point.column + horizontalStep
        )

        guard (0..<level.gridSize).contains(candidate.row),
              (0..<level.gridSize).contains(candidate.column),
              !obstacles.contains(candidate) else {
            return point
        }

        return candidate
    }
}

private struct LevelDefinition: Identifiable {
    let id: Int
    let difficulty: LocalizedStringResource
    let gridSize: Int
    let obstaclesA: Set<GridPoint>
    let obstaclesB: Set<GridPoint>
    let tip: LocalizedStringResource
    let points: [GridPoint]

    var startA: GridPoint { GridPoint(row: gridSize - 1, column: 0) }
    var startB: GridPoint { GridPoint(row: 0, column: 0) }
    var goalA: GridPoint { GridPoint(row: 0, column: gridSize - 1) }
    var goalB: GridPoint { GridPoint(row: gridSize - 1, column: gridSize - 1) }

    init(
        id: Int,
        difficulty: LocalizedStringResource,
        gridSize: Int,
        obstaclesA: Set<GridPoint>,
        obstaclesB: Set<GridPoint>,
        tip: LocalizedStringResource
    ) {
        self.id = id
        self.difficulty = difficulty
        self.gridSize = gridSize
        self.obstaclesA = obstaclesA
        self.obstaclesB = obstaclesB
        self.tip = tip
        points = (0..<gridSize).flatMap { row in
            (0..<gridSize).map { column in
                GridPoint(row: row, column: column)
            }
        }
    }

    static let levels: [LevelDefinition] = [
        LevelDefinition(
            id: 0,
            difficulty: "入門",
            gridSize: 3,
            obstaclesA: [GridPoint(row: 0, column: 1)],
            obstaclesB: [GridPoint(row: 1, column: 0)],
            tip: "先觀察左右反轉。讓角色碰到邊界停住，就能單獨調整另一位。"
        ),
        LevelDefinition(
            id: 1,
            difficulty: "簡單",
            gridSize: 4,
            obstaclesA: [
                GridPoint(row: 2, column: 3),
                GridPoint(row: 0, column: 2)
            ],
            obstaclesB: [
                GridPoint(row: 2, column: 1),
                GridPoint(row: 1, column: 0)
            ],
            tip: "障礙不只是阻擋，也能幫你固定角色。先找能讓其中一位停下的方向。"
        ),
        LevelDefinition(
            id: 2,
            difficulty: "普通",
            gridSize: 5,
            obstaclesA: [
                GridPoint(row: 1, column: 3),
                GridPoint(row: 3, column: 1)
            ],
            obstaclesB: [
                GridPoint(row: 0, column: 1),
                GridPoint(row: 3, column: 4)
            ],
            tip: "先利用邊界或障礙讓其中一位角色停住，再移動另一位；不要急著同時接近出口。"
        ),
        LevelDefinition(
            id: 3,
            difficulty: "困難",
            gridSize: 6,
            obstaclesA: [
                GridPoint(row: 1, column: 2),
                GridPoint(row: 3, column: 0),
                GridPoint(row: 1, column: 5),
                GridPoint(row: 4, column: 3)
            ],
            obstaclesB: [
                GridPoint(row: 5, column: 4),
                GridPoint(row: 5, column: 1),
                GridPoint(row: 2, column: 0),
                GridPoint(row: 1, column: 4)
            ],
            tip: "把路線分成幾個小目標：先對齊列，再利用障礙改變兩人的相對位置。"
        ),
        LevelDefinition(
            id: 4,
            difficulty: "專家",
            gridSize: 7,
            obstaclesA: [
                GridPoint(row: 0, column: 2),
                GridPoint(row: 5, column: 6),
                GridPoint(row: 2, column: 1),
                GridPoint(row: 1, column: 6),
                GridPoint(row: 5, column: 2),
                GridPoint(row: 5, column: 5)
            ],
            obstaclesB: [
                GridPoint(row: 5, column: 5),
                GridPoint(row: 5, column: 2),
                GridPoint(row: 2, column: 0),
                GridPoint(row: 0, column: 3),
                GridPoint(row: 3, column: 2),
                GridPoint(row: 4, column: 2)
            ],
            tip: "先規劃哪一位要被卡住，再連續移動另一位。每次脫離障礙前，先預想兩步。"
        )
    ]
}

private struct GridPoint: Hashable, Identifiable {
    let row: Int
    let column: Int

    var id: Int {
        row * 100 + column
    }
}

private enum MoveDirection: CaseIterable {
    case up
    case down
    case left
    case right

    var rowStep: Int {
        switch self {
        case .up: -1
        case .down: 1
        case .left, .right: 0
        }
    }

    var columnStep: Int {
        switch self {
        case .left: -1
        case .right: 1
        case .up, .down: 0
        }
    }
}

#Preview {
    ContentView()
}
