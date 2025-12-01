import SwiftUI

struct OnboardingView: View {
    @ObservedObject var dataManager: GameDataManager
    @State private var currentPage = 0
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8
    @State private var isTransitioning = false
    @State private var transitionTask: DispatchWorkItem?
    
    let pages = [
        OnboardingPage(
            icon: "road.lanes",
            title: "Enter the Neon Roads",
            description: "Navigate through shifting lanes and glowing pathways in this abstract realm"
        ),
        OnboardingPage(
            icon: "sparkles",
            title: "Master the Challenges",
            description: "Test your reflexes and spatial awareness across diverse mini-games"
        ),
        OnboardingPage(
            icon: "hexagon.fill",
            title: "Collect Fragments",
            description: "Gather glowing geometric fragments as you conquer each level"
        )
    ]
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            // Animated background elements
            GeometryReader { geometry in
                ForEach(0..<6, id: \.self) { index in
                    AnimatedNeonLine(
                        color: index % 2 == 0 ? Color("AppAccentPrimary") : Color("AppAccentSecondary"),
                        delay: Double(index) * 0.3,
                        geometry: geometry
                    )
                }
            }
            .opacity(0.3)
            
            VStack(spacing: 40) {
                // Skip button
                HStack {
                    Spacer()
                    Button(action: { dataManager.completeOnboarding() }) {
                        Text("Skip")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                Spacer()
                
                // Page content
                VStack(spacing: 30) {
                    Image(systemName: pages[currentPage].icon)
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color("AppAccentPrimary"), Color("AppAccentSecondary")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color("AppAccentPrimary").opacity(0.5), radius: 20)
                    
                    Text(pages[currentPage].title)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text(pages[currentPage].description)
                        .font(.system(size: 18, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .opacity(opacity)
                .scaleEffect(scale)
                
                Spacer()
                
                // Page indicators
                HStack(spacing: 12) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Color("AppAccentPrimary") : Color.white.opacity(0.3))
                            .frame(width: 10, height: 10)
                            .scaleEffect(index == currentPage ? 1.2 : 1.0)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 20)
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button(action: previousPage) {
                            Text("Back")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color("AppAccentPrimary"))
                                .frame(width: 120, height: 50)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(25)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Color("AppAccentPrimary"), lineWidth: 2)
                                )
                        }
                    }
                    
                    Button(action: nextPage) {
                        Text(currentPage == pages.count - 1 ? "Start" : "Next")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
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
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                opacity = 1
                scale = 1
            }
        }
    }
    
    func nextPage() {
        guard !isTransitioning else { return }
        
        if currentPage < pages.count - 1 {
            isTransitioning = true
            transitionTask?.cancel()
            
            withAnimation(.easeOut(duration: 0.3)) {
                opacity = 0
                scale = 0.8
            }
            
            let task = DispatchWorkItem {
                currentPage += 1
                withAnimation(.easeOut(duration: 0.4)) {
                    opacity = 1
                    scale = 1
                }
                isTransitioning = false
            }
            transitionTask = task
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: task)
        } else {
            dataManager.completeOnboarding()
        }
    }
    
    func previousPage() {
        guard !isTransitioning else { return }
        
        isTransitioning = true
        transitionTask?.cancel()
        
        withAnimation(.easeOut(duration: 0.3)) {
            opacity = 0
            scale = 0.8
        }
        
        let task = DispatchWorkItem {
            currentPage -= 1
            withAnimation(.easeOut(duration: 0.4)) {
                opacity = 1
                scale = 1
            }
            isTransitioning = false
        }
        transitionTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: task)
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}

struct AnimatedNeonLine: View {
    let color: Color
    let delay: Double
    let geometry: GeometryProxy
    @State private var offset: CGFloat = 0
    let yPosition: CGFloat
    
    init(color: Color, delay: Double, geometry: GeometryProxy) {
        self.color = color
        self.delay = delay
        self.geometry = geometry
        self.yPosition = CGFloat.random(in: -100...geometry.size.height + 100)
    }
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [color.opacity(0), color, color.opacity(0)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: geometry.size.width * 1.5, height: 3)
            .rotationEffect(.degrees(45))
            .offset(x: offset, y: yPosition)
            .onAppear {
                withAnimation(
                    Animation.linear(duration: 3)
                        .repeatForever(autoreverses: false)
                        .delay(delay)
                ) {
                    offset = geometry.size.width
                }
            }
    }
}

