import SwiftUI

struct HomeView: View {
    @ObservedObject var dataManager: GameDataManager
    @State private var selectedGame: GameType? = nil
    @State private var cardAppearance: [Bool] = [false, false, false]
    @State private var animationTasks: [DispatchWorkItem] = []
    
    enum SheetType: Identifiable {
        case difficulty(GameType)
        case game(GameType, Difficulty, Int)
        
        var id: String {
            switch self {
            case .difficulty(let game):
                return "diff-\(game.rawValue)"
            case .game(let game, let difficulty, let level):
                return "game-\(game.rawValue)-\(difficulty.rawValue)-\(level)"
            }
        }
    }
    
    @State private var activeSheet: SheetType?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    // Header section
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Welcome Back")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.7))
                                
                                Text("Neon Pathways")
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            
                            // Fragments display
                            HStack(spacing: 8) {
                                Image(systemName: "hexagon.fill")
                                    .foregroundColor(Color("AppAccentSecondary"))
                                Text("\(dataManager.progress.fragmentsCollected)")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.1))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color("AppAccentSecondary").opacity(0.5), lineWidth: 1)
                            )
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                    }
                    
                    // Stats summary
                    HStack(spacing: 16) {
                        StatCard(
                            icon: "checkmark.circle.fill",
                            value: "\(dataManager.progress.totalLevelsCompleted)",
                            label: "Levels"
                        )
                        
                        StatCard(
                            icon: "flame.fill",
                            value: "\(dataManager.progress.bestStreak)",
                            label: "Best Streak"
                        )
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Games section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Choose Your Challenge")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.top, 32)
                        
                        ForEach(Array(GameType.allCases.enumerated()), id: \.element) { index, game in
                        GameCard(
                            game: game,
                            dataManager: dataManager,
                            isVisible: cardAppearance[index]
                        )
                        .onTapGesture {
                            activeSheet = .difficulty(game)
                        }
                        .padding(.horizontal, 24)
                        }
                    }
                    .padding(.bottom, 120)  // Отступ для TabBar
                }
            }
            .background(
                ZStack {
                    Color("AppBackground")
                        .ignoresSafeArea()
                    
                    GeometryReader { geometry in
                        ForEach(0..<3, id: \.self) { index in
                            NeonCircle(
                                color: index % 2 == 0 ? Color("AppAccentPrimary") : Color("AppAccentSecondary"),
                                size: [120.0, 150.0, 180.0][index],
                                delay: Double(index) * 0.5,
                                geometrySize: geometry.size
                            )
                        }
                    }
                    .opacity(0.15)
                }
            )
            .navigationBarHidden(true)
            .sheet(item: $activeSheet) { sheetType in
                switch sheetType {
                case .difficulty(let game):
                    DifficultySelectionSheetV2(
                        game: game,
                        dataManager: dataManager,
                        onStartGame: { difficulty, level in
                            activeSheet = .game(game, difficulty, level)
                        }
                    )
                case .game(let game, let difficulty, let level):
                    GameView(game: game, difficulty: difficulty, level: level, dataManager: dataManager)
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            animateCards()
        }
        .onDisappear {
            animationTasks.forEach { $0.cancel() }
            animationTasks.removeAll()
        }
    }
    
    func animateCards() {
        // Cancel any existing tasks
        animationTasks.forEach { $0.cancel() }
        animationTasks.removeAll()
        
        // Reset appearance state
        cardAppearance = [false, false, false]
        
        for index in 0..<cardAppearance.count {
            let task = DispatchWorkItem {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    cardAppearance[index] = true
                }
            }
            animationTasks.append(task)
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.15, execute: task)
        }
    }
}

struct GameCard: View {
    let game: GameType
    @ObservedObject var dataManager: GameDataManager
    let isVisible: Bool
    
    var completedLevels: Int {
        var total = 0
        for difficulty in Difficulty.allCases {
            let key = "\(game.rawValue)_\(difficulty.rawValue)"
            total += dataManager.progress.completedLevels[key]?.count ?? 0
        }
        return total
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: game.icon)
                    .font(.system(size: 32))
                    .foregroundColor(Color("AppAccentPrimary"))
                    .frame(width: 60, height: 60)
                    .background(
                        Circle()
                            .fill(Color("AppAccentPrimary").opacity(0.2))
                    )
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(game.rawValue)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(game.description)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color("AppAccentSecondary"))
            }
            
            if completedLevels > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Color("AppAccentSecondary"))
                    Text("\(completedLevels) levels completed")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.white.opacity(0.03)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color("AppAccentPrimary").opacity(0.3),
                            Color("AppAccentSecondary").opacity(0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color("AppAccentPrimary").opacity(0.2), radius: 10)
        .scaleEffect(isVisible ? 1 : 0.8)
        .opacity(isVisible ? 1 : 0)
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color("AppAccentPrimary"))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(label)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

struct NeonCircle: View {
    let color: Color
    let size: CGFloat
    let delay: Double
    let geometrySize: CGSize
    @State private var scale: CGFloat = 1
    @State private var x: CGFloat = 0
    @State private var y: CGFloat = 0
    
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(0.4), color.opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(width: size, height: size)
            .position(x: x, y: y)
            .scaleEffect(scale)
            .onAppear {
                x = CGFloat.random(in: 0...geometrySize.width)
                y = CGFloat.random(in: 0...geometrySize.height)
                withAnimation(
                    Animation.easeInOut(duration: 2)
                        .repeatForever(autoreverses: true)
                        .delay(delay)
                ) {
                    scale = 1.3
                }
            }
    }
}

