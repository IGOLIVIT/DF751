import SwiftUI

struct PathShiftGame: View {
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var dataManager: GameDataManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var pathOffset: CGFloat = 0
    @State private var targetOffset: CGFloat = 0
    @State private var score: Int = 0
    @State private var lives: Int = 3
    @State private var gameState: GameState = .playing
    @State private var speed: Double = 2.0
    @State private var successCount: Int = 0
    @State private var showFeedback: Bool = false
    @State private var feedbackText: String = ""
    @State private var feedbackColor: Color = .green
    @State private var animationTask: DispatchWorkItem?
    @State private var isPaused: Bool = false
    @State private var showExitAlert: Bool = false
    
    enum GameState {
        case playing, won, lost, paused
    }
    
    var targetScore: Int {
        switch difficulty {
        case .easy: return 10
        case .normal: return 15
        case .hard: return 20
        }
    }
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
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
                            Image(systemName: "star.fill")
                                .foregroundColor(Color("AppAccentPrimary"))
                            Text("\(score)/\(targetScore)")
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
                            togglePause()
                            resetGame()
                        },
                        onExit: { presentationMode.wrappedValue.dismiss() }
                    )
                }
                
                // Game area
                else if gameState == .playing {
                    VStack(spacing: 40) {
                        Text("Tap when paths align!")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                        
                        ZStack {
                            // Static target path
                            PathLane(offset: targetOffset, color: Color("AppAccentSecondary").opacity(0.5))
                            
                            // Moving path
                            PathLane(offset: pathOffset, color: Color("AppAccentPrimary"))
                            
                            // Feedback overlay
                            if showFeedback {
                                Text(feedbackText)
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(feedbackColor)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .frame(height: 200)
                        .onAppear {
                            startGame()
                        }
                        
                        Button(action: checkAlignment) {
                            Text("ALIGN")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(Color("AppBackground"))
                                .frame(width: 200, height: 60)
                                .background(
                                    LinearGradient(
                                        colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(30)
                                .shadow(color: Color("AppAccentPrimary").opacity(0.5), radius: 10)
                        }
                    }
                } else if gameState == .won {
                    VictoryView(
                        fragmentsEarned: dataManager.progress.isLevelCompleted(game: .pathShift, difficulty: difficulty, level: level) ? 0 : getFragmentsEarned(),
                        onContinue: {
                            dataManager.completeLevel(
                                game: .pathShift,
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
            animationTask?.cancel()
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
        if isPaused {
            animationTask?.cancel()
        } else {
            animatePath()
        }
    }
    
    func startGame() {
        setNewTargetPosition()
        animatePath()
    }
    
    func setNewTargetPosition() {
        targetOffset = CGFloat.random(in: -80...80)
    }
    
    func animatePath() {
        guard gameState == .playing && !isPaused else { return }
        
        withAnimation(.linear(duration: speed)) {
            pathOffset = pathOffset == -100 ? 100 : -100
        }
        
        animationTask?.cancel()
        let task = DispatchWorkItem { [self] in
            animatePath()
        }
        animationTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + speed, execute: task)
    }
    
    func checkAlignment() {
        let difference = abs(pathOffset - targetOffset)
        
        if difference < 15 {
            // Perfect alignment
            score += 1
            successCount += 1
            showSuccessFeedback()
            
            if score >= targetScore {
                animationTask?.cancel()
                gameState = .won
            } else {
                setNewTargetPosition()
                if successCount % 3 == 0 && speed > 0.8 {
                    speed -= 0.15
                }
            }
        } else {
            // Missed
            lives -= 1
            showFailureFeedback()
            
            if lives <= 0 {
                animationTask?.cancel()
                gameState = .lost
                dataManager.resetStreak()
            }
        }
    }
    
    func showSuccessFeedback() {
        feedbackText = "Perfect!"
        feedbackColor = .green
        withAnimation {
            showFeedback = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation {
                showFeedback = false
            }
        }
    }
    
    func showFailureFeedback() {
        feedbackText = "Miss!"
        feedbackColor = .red
        withAnimation {
            showFeedback = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation {
                showFeedback = false
            }
        }
    }
    
    func resetGame() {
        animationTask?.cancel()
        score = 0
        lives = 3
        gameState = .playing
        speed = 2.0
        successCount = 0
        pathOffset = 0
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

struct PathLane: View {
    let offset: CGFloat
    let color: Color
    
    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                Rectangle()
                    .fill(color)
                    .frame(width: 80, height: 8)
                    .cornerRadius(4)
                    .offset(x: offset, y: CGFloat(index - 1) * 30)
            }
        }
    }
}

