//
//  ContentView.swift
//  DF751
//
//  Created by IGOR on 29/11/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var dataManager = GameDataManager.shared
    
    var body: some View {
        ZStack {
            if !dataManager.hasCompletedOnboarding {
                OnboardingView(dataManager: dataManager)
            } else {
                MainTabView(dataManager: dataManager)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct MainTabView: View {
    @ObservedObject var dataManager: GameDataManager
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            Group {
                switch selectedTab {
                case 0:
                    HomeView(dataManager: dataManager)
                case 1:
                    GamesView(dataManager: dataManager)
                case 2:
                    SettingsView(dataManager: dataManager)
                default:
                    HomeView(dataManager: dataManager)
                }
            }
            
            // Custom Tab Bar
            HStack(spacing: 0) {
                TabBarButton(
                    icon: "house.fill",
                    title: "Home",
                    isSelected: selectedTab == 0,
                    action: { selectedTab = 0 }
                )
                
                TabBarButton(
                    icon: "gamecontroller.fill",
                    title: "Games",
                    isSelected: selectedTab == 1,
                    action: { selectedTab = 1 }
                )
                
                TabBarButton(
                    icon: "gearshape.fill",
                    title: "Settings",
                    isSelected: selectedTab == 2,
                    action: { selectedTab = 2 }
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color("AppBackground").opacity(0.95))
                    .shadow(color: Color("AppAccentPrimary").opacity(0.2), radius: 20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 30)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color("AppAccentPrimary").opacity(0.3),
                                        Color("AppAccentSecondary").opacity(0.3)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .background(Color("AppBackground").ignoresSafeArea())
    }
}

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? Color("AppAccentPrimary") : .white.opacity(0.5))
                
                Text(title)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? Color("AppAccentPrimary") : .white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                isSelected ?
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color("AppAccentPrimary").opacity(0.15))
                : nil
            )
            .animation(.spring(response: 0.3), value: isSelected)
        }
    }
}

#Preview {
    ContentView()
}
