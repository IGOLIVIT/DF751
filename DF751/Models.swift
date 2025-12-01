import Foundation
import SwiftUI
import Combine

// MARK: - Game Types
enum GameType: String, Codable, CaseIterable {
    case pathShift = "Path Shift Challenge"
    case neonRoute = "Neon Route Match"
    case flowlineRunner = "Flowline Runner"
    
    var description: String {
        switch self {
        case .pathShift:
            return "Align shifting neon paths with perfect timing"
        case .neonRoute:
            return "Recreate glowing lane patterns from your recall"
        case .flowlineRunner:
            return "Navigate dynamic neon highways avoiding obstacles"
        }
    }
    
    var icon: String {
        switch self {
        case .pathShift:
            return "arrow.left.arrow.right"
        case .neonRoute:
            return "sparkles"
        case .flowlineRunner:
            return "bolt.fill"
        }
    }
}

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var color: Color {
        switch self {
        case .easy:
            return .green
        case .normal:
            return Color("AppAccentPrimary")
        case .hard:
            return .red
        }
    }
}

// MARK: - Game Progress
struct GameProgress: Codable {
    var completedLevels: [String: [Int]] = [:] // "gameType_difficulty": [level numbers]
    var fragmentsCollected: Int = 0
    var bestStreak: Int = 0
    var currentStreak: Int = 0
    
    func isLevelCompleted(game: GameType, difficulty: Difficulty, level: Int) -> Bool {
        let key = "\(game.rawValue)_\(difficulty.rawValue)"
        return completedLevels[key]?.contains(level) ?? false
    }
    
    mutating func completeLevel(game: GameType, difficulty: Difficulty, level: Int, fragmentsEarned: Int) {
        let key = "\(game.rawValue)_\(difficulty.rawValue)"
        if completedLevels[key] == nil {
            completedLevels[key] = []
        }
        if !completedLevels[key]!.contains(level) {
            completedLevels[key]!.append(level)
            fragmentsCollected += fragmentsEarned
            currentStreak += 1
            if currentStreak > bestStreak {
                bestStreak = currentStreak
            }
        }
    }
    
    mutating func resetStreak() {
        currentStreak = 0
    }
    
    var totalLevelsCompleted: Int {
        completedLevels.values.reduce(0) { $0 + $1.count }
    }
}

// MARK: - Data Manager
class GameDataManager: ObservableObject {
    static let shared = GameDataManager()
    
    @Published var progress: GameProgress = GameProgress()
    @Published var hasCompletedOnboarding: Bool = false
    
    private let progressKey = "gameProgress"
    private let onboardingKey = "hasCompletedOnboarding"
    
    init() {
        loadProgress()
        loadOnboardingStatus()
    }
    
    func loadProgress() {
        if let data = UserDefaults.standard.data(forKey: progressKey),
           let decoded = try? JSONDecoder().decode(GameProgress.self, from: data) {
            progress = decoded
        }
    }
    
    func saveProgress() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: progressKey)
        }
    }
    
    func loadOnboardingStatus() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }
    
    func completeLevel(game: GameType, difficulty: Difficulty, level: Int, fragmentsEarned: Int) {
        progress.completeLevel(game: game, difficulty: difficulty, level: level, fragmentsEarned: fragmentsEarned)
        saveProgress()
    }
    
    func resetProgress() {
        progress = GameProgress()
        saveProgress()
        // Also reset onboarding to give full reset experience
        hasCompletedOnboarding = false
        UserDefaults.standard.set(false, forKey: onboardingKey)
    }
    
    func resetStreak() {
        progress.resetStreak()
        saveProgress()
    }
}

