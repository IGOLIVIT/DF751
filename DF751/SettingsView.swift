import SwiftUI

struct SettingsView: View {
    @ObservedObject var dataManager: GameDataManager
    @State private var showResetAlert = false
    @State private var showResetConfirmation = false
    @State private var backgroundPositions: [(CGFloat, CGFloat)] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Settings")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Statistics Section
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Statistics")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        VStack(spacing: 16) {
                            StatisticCard(
                                icon: "gamecontroller.fill",
                                title: "Total Levels Completed",
                                value: "\(dataManager.progress.totalLevelsCompleted)",
                                color: Color("AppAccentPrimary")
                            )
                            
                            StatisticCard(
                                icon: "hexagon.fill",
                                title: "Fragments Collected",
                                value: "\(dataManager.progress.fragmentsCollected)",
                                color: Color("AppAccentSecondary")
                            )
                            
                            StatisticCard(
                                icon: "flame.fill",
                                title: "Best Streak",
                                value: "\(dataManager.progress.bestStreak)",
                                color: .orange
                            )
                            
                            StatisticCard(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "Current Streak",
                                value: "\(dataManager.progress.currentStreak)",
                                color: .green
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Game Breakdown
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Game Breakdown")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        VStack(spacing: 16) {
                            ForEach(GameType.allCases, id: \.self) { game in
                                GameStatsCard(game: game, dataManager: dataManager)
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Fragment Display
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Collected Fragments")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        FragmentGrid(count: dataManager.progress.fragmentsCollected)
                            .padding(.horizontal, 24)
                    }
                    
                    // Reset Progress
                    VStack(spacing: 16) {
                        Button(action: { showResetAlert = true }) {
                            HStack {
                                Image(systemName: "arrow.counterclockwise.circle.fill")
                                    .font(.system(size: 20))
                                Text("Reset Progress")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(
                                RoundedRectangle(cornerRadius: 30)
                                    .fill(Color.red.opacity(0.7))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(Color.red, lineWidth: 2)
                            )
                        }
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
                        ForEach(0..<3, id: \.self) { index in
                            if index < backgroundPositions.count {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color("AppAccentPrimary").opacity(0.1),
                                                Color.clear
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 200, height: 200)
                                    .rotationEffect(.degrees(Double(index) * 45))
                                    .position(
                                        x: backgroundPositions[index].0,
                                        y: backgroundPositions[index].1
                                    )
                            }
                        }
                    }
                    .opacity(0.3)
                    .onAppear {
                        if backgroundPositions.isEmpty {
                            backgroundPositions = [
                                (100, 150),
                                (300, 400),
                                (200, 600)
                            ]
                        }
                    }
                }
            )
            .navigationBarHidden(true)
            .alert("Reset Progress", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    dataManager.resetProgress()
                    showResetConfirmation = true
                }
            } message: {
                Text("Are you sure you want to reset all progress? This action cannot be undone.")
            }
            .alert("Progress Reset", isPresented: $showResetConfirmation) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("All progress has been successfully reset.")
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct StatisticCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(color.opacity(0.2))
                )
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                
                Text(value)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

struct GameStatsCard: View {
    let game: GameType
    @ObservedObject var dataManager: GameDataManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: game.icon)
                    .font(.system(size: 24))
                    .foregroundColor(Color("AppAccentPrimary"))
                
                Text(game.rawValue)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            HStack(spacing: 12) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    VStack(spacing: 6) {
                        let count = getLevelCount(for: difficulty)
                        Text("\(count)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text(difficulty.rawValue)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.05))
                    )
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
    
    func getLevelCount(for difficulty: Difficulty) -> Int {
        let key = "\(game.rawValue)_\(difficulty.rawValue)"
        return dataManager.progress.completedLevels[key]?.count ?? 0
    }
}

struct FragmentGrid: View {
    let count: Int
    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 6)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if count > 0 {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(0..<min(count, 60), id: \.self) { index in
                        Image(systemName: "hexagon.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: Color("AppAccentSecondary").opacity(0.5), radius: 5)
                    }
                }
                
                if count > 60 {
                    Text("+ \(count - 60) more fragments")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.top, 8)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "hexagon")
                        .font(.system(size: 48))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text("No fragments collected yet")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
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
    }
}

