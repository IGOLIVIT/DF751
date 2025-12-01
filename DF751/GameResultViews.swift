import SwiftUI

struct VictoryView: View {
    let fragmentsEarned: Int
    let onContinue: () -> Void
    let onRetry: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var rotation: Double = 0
    @State private var isProcessing: Bool = false
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "star.circle.fill")
                .font(.system(size: 100))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .scaleEffect(scale)
                .rotationEffect(.degrees(rotation))
                .shadow(color: Color("AppAccentPrimary").opacity(0.5), radius: 20)
            
            Text("Level Complete!")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: "hexagon.fill")
                        .font(.system(size: 32))
                        .foregroundColor(Color("AppAccentSecondary"))
                    Text("+\(fragmentsEarned) Fragments")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color("AppAccentSecondary").opacity(0.5), lineWidth: 2)
                )
            }
            
            VStack(spacing: 16) {
                Button(action: {
                    guard !isProcessing else { return }
                    isProcessing = true
                    onContinue()
                }) {
                    Text("Continue")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(Color("AppBackground"))
                        .frame(width: 250, height: 60)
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
                .disabled(isProcessing)
                .opacity(isProcessing ? 0.6 : 1.0)
                
                Button(action: {
                    guard !isProcessing else { return }
                    isProcessing = true
                    onRetry()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        isProcessing = false
                    }
                }) {
                    Text("Play Again")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("AppAccentPrimary"))
                        .frame(width: 250, height: 60)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(30)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(Color("AppAccentPrimary"), lineWidth: 2)
                        )
                }
                .disabled(isProcessing)
                .opacity(isProcessing ? 0.6 : 1.0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                scale = 1
            }
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

struct DefeatView: View {
    let onRetry: () -> Void
    let onExit: () -> Void
    
    @State private var opacity: Double = 0
    @State private var isProcessing: Bool = false
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(.red)
                .shadow(color: .red.opacity(0.5), radius: 20)
            
            Text("Level Failed")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text("Don't give up! Try again.")
                .font(.system(size: 18, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            VStack(spacing: 16) {
                Button(action: {
                    guard !isProcessing else { return }
                    isProcessing = true
                    onRetry()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        isProcessing = false
                    }
                }) {
                    Text("Try Again")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(Color("AppBackground"))
                        .frame(width: 250, height: 60)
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
                .disabled(isProcessing)
                .opacity(isProcessing ? 0.6 : 1.0)
                
                Button(action: {
                    guard !isProcessing else { return }
                    isProcessing = true
                    onExit()
                }) {
                    Text("Exit")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 250, height: 60)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(30)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )
                }
                .disabled(isProcessing)
                .opacity(isProcessing ? 0.6 : 1.0)
            }
        }
        .opacity(opacity)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                opacity = 1
            }
        }
    }
}

struct DifficultySelectionSheetV2: View {
    let game: GameType
    @ObservedObject var dataManager: GameDataManager
    let onStartGame: (Difficulty, Int) -> Void
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var selectedLevel: Int = 1
    
    var maxLevels: Int {
        switch game {
        case .flowlineRunner: return 25
        default: return 20
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: game.icon)
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text(game.rawValue)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text(game.description)
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .padding(.top, 30)
                    
                    // Difficulty Selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Select Difficulty")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        HStack(spacing: 12) {
                            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                Button(action: { selectedDifficulty = difficulty }) {
                                    VStack(spacing: 8) {
                                        Text(difficulty.rawValue)
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundColor(selectedDifficulty == difficulty ? Color("AppBackground") : .white)
                                        
                                        let count = getLevelCount(for: difficulty)
                                        if count > 0 {
                                            Text("\(count)/\(maxLevels)")
                                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                                .foregroundColor(selectedDifficulty == difficulty ? Color("AppBackground").opacity(0.7) : .white.opacity(0.6))
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        selectedDifficulty == difficulty ?
                                        LinearGradient(
                                            colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ) :
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(16)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(
                                                selectedDifficulty == difficulty ?
                                                Color("AppAccentSecondary") :
                                                Color.white.opacity(0.2),
                                                lineWidth: 2
                                            )
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Level Selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Select Level")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        LazyVGrid(columns: [
                            GridItem(.adaptive(minimum: 60), spacing: 12)
                        ], spacing: 12) {
                            ForEach(1...maxLevels, id: \.self) { level in
                                LevelButton(
                                    level: level,
                                    isSelected: selectedLevel == level,
                                    isCompleted: dataManager.progress.isLevelCompleted(
                                        game: game,
                                        difficulty: selectedDifficulty,
                                        level: level
                                    ),
                                    action: { selectedLevel = level }
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Start Button
                    Button(action: { onStartGame(selectedDifficulty, selectedLevel) }) {
                        Text("Start Level \(selectedLevel)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(Color("AppBackground"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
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
                    .padding(.horizontal, 24)
                    .padding(.bottom, 30)
                }
            }
            .background(Color("AppBackground").ignoresSafeArea())
            .navigationBarItems(trailing: Button(action: { presentationMode.wrappedValue.dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white.opacity(0.7))
            })
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func getLevelCount(for difficulty: Difficulty) -> Int {
        let key = "\(game.rawValue)_\(difficulty.rawValue)"
        return dataManager.progress.completedLevels[key]?.count ?? 0
    }
}

// Keep for backward compatibility
struct DifficultySelectionSheet: View {
    let game: GameType
    @ObservedObject var dataManager: GameDataManager
    @Binding var selectedDifficulty: Difficulty
    @Binding var selectedLevel: Int
    let onStartGame: () -> Void
    @Environment(\.presentationMode) var presentationMode
    
    var maxLevels: Int {
        switch game {
        case .flowlineRunner: return 25
        default: return 20
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: game.icon)
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text(game.rawValue)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text(game.description)
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .padding(.top, 30)
                    
                    // Difficulty Selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Select Difficulty")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        HStack(spacing: 12) {
                            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                Button(action: { selectedDifficulty = difficulty }) {
                                    VStack(spacing: 8) {
                                        Text(difficulty.rawValue)
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundColor(selectedDifficulty == difficulty ? Color("AppBackground") : .white)
                                        
                                        let count = getLevelCount(for: difficulty)
                                        if count > 0 {
                                            Text("\(count)/\(maxLevels)")
                                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                                .foregroundColor(selectedDifficulty == difficulty ? Color("AppBackground").opacity(0.7) : .white.opacity(0.6))
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        selectedDifficulty == difficulty ?
                                        LinearGradient(
                                            colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ) :
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(16)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(
                                                selectedDifficulty == difficulty ?
                                                Color("AppAccentSecondary") :
                                                Color.white.opacity(0.2),
                                                lineWidth: 2
                                            )
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Level Selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Select Level")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        LazyVGrid(columns: [
                            GridItem(.adaptive(minimum: 60), spacing: 12)
                        ], spacing: 12) {
                            ForEach(1...maxLevels, id: \.self) { level in
                                LevelButton(
                                    level: level,
                                    isSelected: selectedLevel == level,
                                    isCompleted: dataManager.progress.isLevelCompleted(
                                        game: game,
                                        difficulty: selectedDifficulty,
                                        level: level
                                    ),
                                    action: { selectedLevel = level }
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Start Button
                    Button(action: onStartGame) {
                        Text("Start Level \(selectedLevel)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(Color("AppBackground"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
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
                    .padding(.horizontal, 24)
                    .padding(.bottom, 30)
                }
            }
            .background(Color("AppBackground").ignoresSafeArea())
            .navigationBarItems(trailing: Button(action: { presentationMode.wrappedValue.dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white.opacity(0.7))
            })
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func getLevelCount(for difficulty: Difficulty) -> Int {
        let key = "\(game.rawValue)_\(difficulty.rawValue)"
        return dataManager.progress.completedLevels[key]?.count ?? 0
    }
}


struct LevelButton: View {
    let level: Int
    let isSelected: Bool
    let isCompleted: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        isSelected ?
                        LinearGradient(
                            colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(isSelected ? Color("AppBackground") : Color("AppAccentSecondary"))
                        .offset(x: 15, y: -15)
                }
                
                Text("\(level)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(isSelected ? Color("AppBackground") : .white)
            }
            .overlay(
                Circle()
                    .stroke(
                        isCompleted ? Color("AppAccentSecondary") : Color.white.opacity(0.2),
                        lineWidth: 2
                    )
            )
        }
    }
}

struct GameView: View {
    let game: GameType
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var dataManager: GameDataManager
    
    var body: some View {
        Group {
            switch game {
            case .pathShift:
                PathShiftGame(difficulty: difficulty, level: level, dataManager: dataManager)
            case .neonRoute:
                NeonRouteGame(difficulty: difficulty, level: level, dataManager: dataManager)
            case .flowlineRunner:
                FlowlineRunnerGame(difficulty: difficulty, level: level, dataManager: dataManager)
            }
        }
    }
}

