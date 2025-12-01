import SwiftUI

struct PauseOverlay: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onExit: () -> Void
    
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8
    
    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black.opacity(0.85)
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Pause icon
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color("AppAccentPrimary").opacity(0.5), radius: 20)
                
                Text("Game Paused")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                VStack(spacing: 16) {
                    // Resume Button
                    Button(action: onResume) {
                        HStack {
                            Image(systemName: "play.fill")
                                .font(.system(size: 20))
                            Text("Resume")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                        }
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
                    
                    // Restart Button
                    Button(action: onRestart) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 18))
                            Text("Restart Level")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(Color("AppAccentPrimary"))
                        .frame(width: 250, height: 60)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(30)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(Color("AppAccentPrimary"), lineWidth: 2)
                        )
                    }
                    
                    // Exit Button
                    Button(action: onExit) {
                        HStack {
                            Image(systemName: "xmark")
                                .font(.system(size: 18))
                            Text("Exit to Menu")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 250, height: 60)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(30)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )
                    }
                }
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                opacity = 1
                scale = 1
            }
        }
    }
}


