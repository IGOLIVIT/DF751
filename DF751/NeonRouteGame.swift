import SwiftUI

struct NeonRouteGame: View {
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var dataManager: GameDataManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var pattern: [Int] = []
    @State private var userPattern: [Int] = []
    @State private var showPattern: Bool = true
    @State private var score: Int = 0
    @State private var lives: Int = 3
    @State private var gameState: GameState = .playing
    @State private var round: Int = 1
    @State private var selectedSegment: Int? = nil
    @State private var patternTask: DispatchWorkItem?
    @State private var roundTask: DispatchWorkItem?
    @State private var isPaused: Bool = false
    @State private var showExitAlert: Bool = false
    @State private var pausedTimeRemaining: Double = 0
    
    enum GameState {
        case playing, won, lost, paused
    }
    
    var patternLength: Int {
        switch difficulty {
        case .easy: return 3 + round
        case .normal: return 4 + round
        case .hard: return 5 + round
        }
    }
    
    var targetRounds: Int {
        switch difficulty {
        case .easy: return 5
        case .normal: return 7
        case .hard: return 10
        }
    }
    
    let segmentCount = 8
    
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
                            Text("Round \(round)/\(targetRounds)")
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
                    VStack(spacing: 30) {
                        Text(showPattern ? "Observe the pattern..." : "Recreate the pattern!")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                        
                        // Pattern display
                        ZStack {
                            ForEach(0..<segmentCount, id: \.self) { index in
                                RouteSegment(
                                    index: index,
                                    total: segmentCount,
                                    isHighlighted: showPattern ? pattern.contains(index) : userPattern.contains(index),
                                    isSelected: selectedSegment == index
                                )
                                .onTapGesture {
                                    if !showPattern {
                                        handleSegmentTap(index)
                                    }
                                }
                            }
                        }
                        .frame(width: 300, height: 300)
                        
                        if !showPattern {
                            HStack(spacing: 16) {
                                Button(action: clearPattern) {
                                    Text("Clear")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                        .frame(width: 120, height: 50)
                                        .background(Color.red.opacity(0.7))
                                        .cornerRadius(25)
                                }
                                
                                Button(action: checkPattern) {
                                    Text("Submit")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(Color("AppBackground"))
                                        .frame(width: 120, height: 50)
                                        .background(
                                            LinearGradient(
                                                colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .cornerRadius(25)
                                        .shadow(color: Color("AppAccentPrimary").opacity(0.5), radius: 10)
                                }
                                .disabled(userPattern.count != pattern.count)
                                .opacity(userPattern.count == pattern.count ? 1 : 0.5)
                            }
                        }
                    }
                    .onAppear {
                        startNewRound()
                    }
                } else if gameState == .won {
                    VictoryView(
                        fragmentsEarned: dataManager.progress.isLevelCompleted(game: .neonRoute, difficulty: difficulty, level: level) ? 0 : getFragmentsEarned(),
                        onContinue: {
                            dataManager.completeLevel(
                                game: .neonRoute,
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
            patternTask?.cancel()
            roundTask?.cancel()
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
            patternTask?.cancel()
        }
    }
    
    func startNewRound() {
        patternTask?.cancel()
        generatePattern()
        userPattern = []
        showPattern = true
        
        let displayTime: Double = difficulty == .hard ? 2.0 : (difficulty == .normal ? 3.0 : 4.0)
        
        let task = DispatchWorkItem {
            withAnimation {
                showPattern = false
            }
        }
        patternTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + displayTime, execute: task)
    }
    
    func generatePattern() {
        pattern = []
        while pattern.count < patternLength {
            let random = Int.random(in: 0..<segmentCount)
            if !pattern.contains(random) {
                pattern.append(random)
            }
        }
    }
    
    func handleSegmentTap(_ index: Int) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedSegment = index
        }
        
        if userPattern.contains(index) {
            userPattern.removeAll { $0 == index }
        } else if userPattern.count < pattern.count {
            userPattern.append(index)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation {
                selectedSegment = nil
            }
        }
    }
    
    func clearPattern() {
        withAnimation {
            userPattern = []
        }
    }
    
    func checkPattern() {
        let isCorrect = Set(userPattern) == Set(pattern)
        
        if isCorrect {
            score += 1
            round += 1
            
            if round > targetRounds {
                patternTask?.cancel()
                roundTask?.cancel()
                gameState = .won
            } else {
                roundTask?.cancel()
                let task = DispatchWorkItem {
                    guard gameState == .playing else { return }
                    startNewRound()
                }
                roundTask = task
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: task)
            }
        } else {
            lives -= 1
            
            if lives <= 0 {
                patternTask?.cancel()
                roundTask?.cancel()
                gameState = .lost
                dataManager.resetStreak()
            } else {
                roundTask?.cancel()
                let task = DispatchWorkItem {
                    guard gameState == .playing else { return }
                    startNewRound()
                }
                roundTask = task
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: task)
            }
        }
    }
    
    func resetGame() {
        patternTask?.cancel()
        score = 0
        lives = 3
        round = 1
        gameState = .playing
        userPattern = []
        startNewRound()
    }
    
    func getFragmentsEarned() -> Int {
        switch difficulty {
        case .easy: return 5
        case .normal: return 10
        case .hard: return 15
        }
    }
}

struct RouteSegment: View {
    let index: Int
    let total: Int
    let isHighlighted: Bool
    let isSelected: Bool
    
    var body: some View {
        let angle = Double(index) * (360.0 / Double(total))
        let radius: CGFloat = 120
        
        Circle()
            .fill(isHighlighted ? 
                  LinearGradient(
                    colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                  ) : 
                  LinearGradient(
                    colors: [Color.white.opacity(0.2), Color.white.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                  )
            )
            .frame(width: 40, height: 40)
            .overlay(
                Circle()
                    .stroke(isHighlighted ? Color("AppAccentSecondary") : Color.white.opacity(0.3), lineWidth: 2)
            )
            .scaleEffect(isSelected ? 1.2 : 1.0)
            .shadow(color: isHighlighted ? Color("AppAccentPrimary").opacity(0.6) : .clear, radius: 10)
            .offset(
                x: radius * CGFloat(cos(angle * .pi / 180)),
                y: radius * CGFloat(sin(angle * .pi / 180))
            )
            .animation(.spring(response: 0.3), value: isHighlighted)
    }
}

