import SwiftUI

struct FlowlineRunnerGame: View {
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var dataManager: GameDataManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var playerLane: Int = 1 // 0, 1, or 2
    @State private var obstacles: [Obstacle] = []
    @State private var distance: Double = 0
    @State private var gameState: GameState = .playing
    @State private var lives: Int = 3
    @State private var lastObstacleTime: Double = -30
    @State private var gameSpeed: Double = 1.0
    @State private var gameTimer: Timer?
    @State private var lastSpeedIncrease: Int = 0
    @State private var showCollisionFeedback: Bool = false
    @State private var isPaused: Bool = false
    @State private var showExitAlert: Bool = false
    
    enum GameState {
        case playing, won, lost, paused
    }
    
    struct Obstacle: Identifiable {
        let id = UUID()
        var position: Double
        let lane: Int
    }
    
    var targetDistance: Double {
        switch difficulty {
        case .easy: return 100
        case .normal: return 150
        case .hard: return 200
        }
    }
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { showExitAlert = true }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 20) {
                        HStack(spacing: 8) {
                            Image(systemName: "bolt.fill")
                                .foregroundColor(Color("AppAccentPrimary"))
                            Text("\(Int(distance))/\(Int(targetDistance))")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        
                        HStack(spacing: 8) {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.red)
                            Text("\(lives)")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: togglePause) {
                        Image(systemName: isPaused ? "play.circle.fill" : "pause.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                Spacer()
                
                // Pause overlay
                if isPaused {
                    PauseOverlay(
                        onResume: togglePause,
                        onRestart: { 
                            isPaused = false
                            resetGame()
                        },
                        onExit: { presentationMode.wrappedValue.dismiss() }
                    )
                }
                
                else if gameState == .playing {
                    VStack {
                        Text("Swipe to change lanes!")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.bottom, 20)
                        
                        // Game area
                        GeometryReader { geometry in
                            ZStack {
                                // Lanes
                                HStack(spacing: 0) {
                                    ForEach(0..<3, id: \.self) { lane in
                                        Rectangle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        Color("AppAccentPrimary").opacity(0.1),
                                                        Color("AppAccentSecondary").opacity(0.1)
                                                    ],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                )
                                            )
                                            .overlay(
                                                Rectangle()
                                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                            )
                                    }
                                }
                                
                                // Lane dividers - animated
                                ForEach(0..<8, id: \.self) { index in
                                    Rectangle()
                                        .fill(Color("AppAccentSecondary"))
                                        .frame(width: 2, height: 30)
                                        .position(
                                            x: geometry.size.width / 3,
                                            y: CGFloat(index) * 70
                                        )
                                    
                                    Rectangle()
                                        .fill(Color("AppAccentSecondary"))
                                        .frame(width: 2, height: 30)
                                        .position(
                                            x: geometry.size.width * 2 / 3,
                                            y: CGFloat(index) * 70
                                        )
                                }
                                
                                // Player
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 60, height: 60)
                                    .shadow(color: Color("AppAccentPrimary").opacity(0.6), radius: 10)
                                    .overlay(
                                        showCollisionFeedback ?
                                        Circle()
                                            .stroke(Color.red, lineWidth: 4)
                                            .scaleEffect(1.3)
                                            .opacity(0.8)
                                        : nil
                                    )
                                    .position(
                                        x: getLanePosition(playerLane, width: geometry.size.width),
                                        y: geometry.size.height - 80
                                    )
                                
                                // Obstacles
                                ForEach(obstacles) { obstacle in
                                    ObstacleView()
                                        .position(
                                            x: getLanePosition(obstacle.lane, width: geometry.size.width),
                                            y: CGFloat(obstacle.position)
                                        )
                                }
                            }
                        }
                        .frame(height: 500)
                        .gesture(
                            DragGesture()
                                .onEnded { value in
                                    if value.translation.width > 50 && playerLane < 2 {
                                        withAnimation(.spring(response: 0.3)) {
                                            playerLane += 1
                                        }
                                    } else if value.translation.width < -50 && playerLane > 0 {
                                        withAnimation(.spring(response: 0.3)) {
                                            playerLane -= 1
                                        }
                                    }
                                }
                        )
                        
                        // Touch controls
                        HStack(spacing: 40) {
                            Button(action: { moveLeft() }) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 80, height: 80)
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(40)
                            }
                            .disabled(playerLane == 0)
                            .opacity(playerLane == 0 ? 0.3 : 1)
                            
                            Button(action: { moveRight() }) {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 80, height: 80)
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(40)
                            }
                            .disabled(playerLane == 2)
                            .opacity(playerLane == 2 ? 0.3 : 1)
                        }
                        .padding(.top, 20)
                    }
                    .onAppear {
                        startGame()
                    }
                } else if gameState == .won {
                    VictoryView(
                        fragmentsEarned: dataManager.progress.isLevelCompleted(game: .flowlineRunner, difficulty: difficulty, level: level) ? 0 : getFragmentsEarned(),
                        onContinue: {
                            dataManager.completeLevel(
                                game: .flowlineRunner,
                                difficulty: difficulty,
                                level: level,
                                fragmentsEarned: getFragmentsEarned()
                            )
                            presentationMode.wrappedValue.dismiss()
                        },
                        onRetry: resetGame
                    )
                } else {
                    DefeatView(
                        onRetry: resetGame,
                        onExit: { presentationMode.wrappedValue.dismiss() }
                    )
                }
                
                Spacer()
            }
        }
        .onDisappear {
            gameTimer?.invalidate()
        }
        .alert("Exit Game?", isPresented: $showExitAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Exit", role: .destructive) {
                presentationMode.wrappedValue.dismiss()
            }
        } message: {
            Text("Your progress in this level will be lost.")
        }
    }
    
    func togglePause() {
        isPaused.toggle()
        // Don't need to restart timer - it checks isPaused in updateGame
    }
    
    func getLanePosition(_ lane: Int, width: CGFloat) -> CGFloat {
        let laneWidth = width / 3
        return laneWidth * CGFloat(lane) + laneWidth / 2
    }
    
    func moveLeft() {
        if playerLane > 0 {
            withAnimation(.spring(response: 0.3)) {
                playerLane -= 1
            }
        }
    }
    
    func moveRight() {
        if playerLane < 2 {
            withAnimation(.spring(response: 0.3)) {
                playerLane += 1
            }
        }
    }
    
    func startGame() {
        // Only prevent if timer is already running
        if gameTimer != nil && gameTimer!.isValid {
            return
        }
        
        gameTimer?.invalidate()
        
        let timer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { timer in
            guard gameState == .playing else {
                timer.invalidate()
                return
            }
            
            updateGame()
        }
        gameTimer = timer
        RunLoop.current.add(timer, forMode: .common)
    }
    
    func updateGame() {
        guard !isPaused else { return }
        distance += gameSpeed * 0.1  // Замедлили в 10 раз для реалистичной длительности игры
        
        // Increase speed gradually
        let currentMilestone = Int(distance / 25)
        if currentMilestone > lastSpeedIncrease && gameSpeed < 2.0 {
            gameSpeed = min(gameSpeed + 0.1, 2.0)
            lastSpeedIncrease = currentMilestone
        }
        
        // Spawn obstacles
        let spawnInterval = difficulty == .hard ? 15.0 : (difficulty == .normal ? 18.0 : 22.0)
        if distance - lastObstacleTime > spawnInterval {
            spawnObstacle()
            lastObstacleTime = distance
        }
        
        // Update obstacle positions
        obstacles = obstacles.map { obstacle in
            var updated = obstacle
            updated.position += gameSpeed * 2.5  // Скорость движения препятствий
            return updated
        }
        
        // Check collisions
        for obstacle in obstacles {
            if obstacle.lane == playerLane && obstacle.position > 420 && obstacle.position < 480 {
                lives -= 1
                obstacles.removeAll { $0.id == obstacle.id }
                
                // Show collision feedback
                showCollisionFeedback = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    showCollisionFeedback = false
                }
                
                if lives <= 0 {
                    gameState = .lost
                    dataManager.resetStreak()
                    return
                }
            }
        }
        
        // Remove off-screen obstacles
        obstacles.removeAll { $0.position > 600 }
        
        // Check win condition
        if distance >= targetDistance {
            gameState = .won
        }
    }
    
    func spawnObstacle() {
        // 70% chance to not spawn in player's current lane
        let avoidPlayer = Double.random(in: 0...1) < 0.7
        
        var lane = Int.random(in: 0...2)
        if avoidPlayer && obstacles.count < 3 {
            // Try to spawn in different lane
            var attempts = 0
            while lane == playerLane && attempts < 5 {
                lane = Int.random(in: 0...2)
                attempts += 1
            }
        }
        
        obstacles.append(Obstacle(position: -50, lane: lane))
    }
    
    func resetGame() {
        gameTimer?.invalidate()
        gameTimer = nil
        playerLane = 1
        obstacles = []
        distance = 0
        lives = 3
        lastObstacleTime = -30  // Задержка перед первым препятствием
        gameSpeed = 1.0
        lastSpeedIncrease = 0
        showCollisionFeedback = false
        isPaused = false
        gameState = .playing
        startGame()
    }
    
    func getFragmentsEarned() -> Int {
        switch difficulty {
        case .easy: return 5
        case .normal: return 10
        case .hard: return 15
        }
    }
}

struct ObstacleView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(
                LinearGradient(
                    colors: [.red, .orange],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 60, height: 60)
            .shadow(color: .red.opacity(0.6), radius: 10)
            .overlay(
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 24))
            )
    }
}

