import SwiftUI

struct GamesView: View {
    @ObservedObject var dataManager: GameDataManager
    @State private var backgroundPositions: [(CGFloat, CGFloat)] = []
    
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
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Game Collection")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Choose your challenge and difficulty")
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Games list
                    ForEach(GameType.allCases, id: \.self) { game in
                        GameDetailCard(game: game, dataManager: dataManager)
                            .onTapGesture {
                                activeSheet = .difficulty(game)
                            }
                            .padding(.horizontal, 24)
                    }
                    
                    // Progress overview
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Overall Progress")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        VStack(spacing: 12) {
                            ProgressRow(
                                icon: "checkmark.circle.fill",
                                label: "Total Levels Completed",
                                value: "\(dataManager.progress.totalLevelsCompleted)"
                            )
                            
                            ProgressRow(
                                icon: "hexagon.fill",
                                label: "Fragments Collected",
                                value: "\(dataManager.progress.fragmentsCollected)"
                            )
                            
                            ProgressRow(
                                icon: "flame.fill",
                                label: "Current Streak",
                                value: "\(dataManager.progress.currentStreak)"
                            )
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 120)  // Отступ для TabBar
                }
            }
            .background(
                ZStack {
                    Color("AppBackground")
                        .ignoresSafeArea()
                    
                    GeometryReader { geometry in
                        ForEach(0..<4, id: \.self) { index in
                            if index < backgroundPositions.count {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [
                                                (index % 2 == 0 ? Color("AppAccentPrimary") : Color("AppAccentSecondary")).opacity(0.15),
                                                Color.clear
                                            ],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: 150
                                        )
                                    )
                                    .frame(width: 300, height: 300)
                                    .position(
                                        x: backgroundPositions[index].0,
                                        y: backgroundPositions[index].1
                                    )
                            }
                        }
                    }
                    .onAppear {
                        if backgroundPositions.isEmpty {
                            backgroundPositions = [
                                (150, 200),
                                (250, 500),
                                (100, 700),
                                (300, 350)
                            ]
                        }
                    }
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
    }
}

struct GameDetailCard: View {
    let game: GameType
    @ObservedObject var dataManager: GameDataManager
    
    var totalCompleted: Int {
        var total = 0
        for difficulty in Difficulty.allCases {
            let key = "\(game.rawValue)_\(difficulty.rawValue)"
            total += dataManager.progress.completedLevels[key]?.count ?? 0
        }
        return total
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 16) {
                Image(systemName: game.icon)
                    .font(.system(size: 40))
                    .foregroundColor(Color("AppAccentPrimary"))
                    .frame(width: 80, height: 80)
                    .background(
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color("AppAccentPrimary").opacity(0.2),
                                        Color("AppAccentSecondary").opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(game.rawValue)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(game.description)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                }
                
                Spacer()
            }
            
            // Difficulty progress
            HStack(spacing: 12) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    VStack(spacing: 6) {
                        let count = getLevelCount(for: difficulty)
                        Text("\(count)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text(difficulty.rawValue)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(difficulty.color.opacity(0.2))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(difficulty.color.opacity(0.4), lineWidth: 1)
                    )
                }
            }
            
            if totalCompleted > 0 {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(Color("AppAccentSecondary"))
                        .font(.system(size: 14))
                    Text("\(totalCompleted) levels completed")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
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
    }
    
    func getLevelCount(for difficulty: Difficulty) -> Int {
        let key = "\(game.rawValue)_\(difficulty.rawValue)"
        return dataManager.progress.completedLevels[key]?.count ?? 0
    }
}

struct ProgressRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color("AppAccentPrimary"))
                .frame(width: 30)
            
            Text(label)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
    }
}

