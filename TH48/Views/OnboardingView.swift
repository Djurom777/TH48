//
//  OnboardingView.swift
//  TH48
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var animationOffset: CGFloat = 0
    @State private var glowAnimation = false
    @Binding var showOnboarding: Bool
    
    let pages = [
        OnboardingPage(
            title: "Welcome to Neon Quest",
            subtitle: "Experience the future of entertainment",
            description: "Dive into a world of glowing mini-games and personal growth challenges"
        ),
        OnboardingPage(
            title: "Play & Grow",
            subtitle: "Mini-games meet self-development",
            description: "Collect neon rewards while building better habits and skills"
        ),
        OnboardingPage(
            title: "Ready to Glow?",
            subtitle: "Your neon adventure begins now",
            description: "Start your journey with exciting challenges and entertainment"
        )
    ]
    
    var body: some View {
        ZStack {
            // Animated background
            NeonTheme.backgroundGradient
                .ignoresSafeArea()
            
            // Animated neon lines
            AnimatedNeonLines()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Page content
                VStack(spacing: 20) {
                    Text(pages[currentPage].title)
                        .font(.largeTitle)

                        .foregroundColor(NeonTheme.primaryText)
                        .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 15)
                    
                    Text(pages[currentPage].subtitle)
                        .font(.title2)
                        .foregroundColor(NeonTheme.vibrantTurquoise)
                        .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 8)
                    
                    Text(pages[currentPage].description)
                        .font(.body)
                        .foregroundColor(NeonTheme.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .offset(x: animationOffset)
                .animation(.easeInOut(duration: 0.5), value: animationOffset)
                
                Spacer()
                
                // Page indicators
                HStack(spacing: 12) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? NeonTheme.vibrantTurquoise : NeonTheme.metallicGray)
                            .frame(width: 12, height: 12)
                            .neonGlow(
                                color: currentPage == index ? NeonTheme.vibrantTurquoise : .clear,
                                radius: currentPage == index ? 8 : 0
                            )
                            .animation(.easeInOut(duration: 0.3), value: currentPage)
                    }
                }
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button("Back") {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage -= 1
                            }
                        }
                        .buttonStyle(NeonButtonStyle(color: NeonTheme.metallicGray))
                    }
                    
                    Spacer()
                    
                    Button(currentPage == pages.count - 1 ? "Get Started" : "Next") {
                        if currentPage == pages.count - 1 {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                showOnboarding = false
                            }
                        } else {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        }
                    }
                    .buttonStyle(NeonButtonStyle(color: NeonTheme.vibrantTurquoise))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width > 100 && currentPage > 0 {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentPage -= 1
                        }
                    } else if value.translation.width < -100 && currentPage < pages.count - 1 {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentPage += 1
                        }
                    }
                }
        )
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let description: String
}

struct AnimatedNeonLines: View {
    @State private var animationPhase: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Horizontal moving lines
                ForEach(0..<5, id: \.self) { i in
                    Rectangle()
                        .fill(NeonTheme.vibrantTurquoise.opacity(0.3))
                        .frame(height: 2)
                        .offset(x: animationPhase * geometry.size.width - geometry.size.width)
                        .position(x: geometry.size.width / 2, y: CGFloat(i) * geometry.size.height / 4)
                        .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 5)
                }
                
                // Vertical moving lines
                ForEach(0..<3, id: \.self) { i in
                    Rectangle()
                        .fill(NeonTheme.neonBlue.opacity(0.2))
                        .frame(width: 2)
                        .offset(y: animationPhase * geometry.size.height - geometry.size.height)
                        .position(x: CGFloat(i) * geometry.size.width / 2, y: geometry.size.height / 2)
                        .neonGlow(color: NeonTheme.neonBlue, radius: 3)
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                animationPhase = 2
            }
        }
    }
}

struct NeonButtonStyle: ButtonStyle {
    let color: Color
    @State private var isPressed = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 30)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(color.opacity(isPressed ? 0.8 : 0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(color, lineWidth: 2)
                    )
            )
            .foregroundColor(NeonTheme.primaryText)
            .font(.headline)
            .neonGlow(color: color, radius: isPressed ? 15 : 10)
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
            .onChange(of: configuration.isPressed) { newValue in
                isPressed = newValue
            }
    }
}

#Preview {
    OnboardingView(showOnboarding: .constant(true))
}