//
//  MainMenuView.swift
//  TH48
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct MainMenuView: View {
    @State private var selectedTab = 0
    @State private var pulseAnimation = false
    
    var body: some View {
        ZStack {
            // Background gradient
            NeonTheme.backgroundGradient
                .ignoresSafeArea()
            
            // Background pulse animation
            BackgroundPulse()
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 10) {
                    Text("NEON QUEST")
                        .font(.largeTitle)

                        .foregroundColor(NeonTheme.primaryText)
                        .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 20)
                    
                    Text("Choose Your Adventure")
                        .font(.subheadline)
                        .foregroundColor(NeonTheme.secondaryText)
                }
                .padding(.top, 20)
                .padding(.bottom, 40)
                
                // Main content area
                TabView(selection: $selectedTab) {
                    MiniGamesView()
                        .tag(0)
                    
                    SelfDevelopmentView()
                        .tag(1)
                    
                    EntertainmentView()
                        .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                Spacer()
                
                // Custom bottom navigation
                NeonBottomNavigation(selectedTab: $selectedTab)
                    .padding(.bottom, 30)
            }
        }
    }
}

struct BackgroundPulse: View {
    @State private var pulseScale: CGFloat = 1.0
    @State private var pulseOpacity: Double = 0.3
    
    var body: some View {
        Circle()
            .fill(NeonTheme.vibrantTurquoise.opacity(pulseOpacity))
            .frame(width: 300, height: 300)
            .scaleEffect(pulseScale)
            .blur(radius: 50)
            .onAppear {
                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                    pulseScale = 1.5
                    pulseOpacity = 0.1
                }
            }
    }
}

struct NeonBottomNavigation: View {
    @Binding var selectedTab: Int
    
    let tabs = [
        (icon: "gamecontroller.fill", title: "Games", color: NeonTheme.vibrantTurquoise),
        (icon: "chart.line.uptrend.xyaxis", title: "Growth", color: NeonTheme.emeraldGreen),
        (icon: "star.fill", title: "Fun", color: NeonTheme.electricRed)
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { index in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedTab = index
                    }
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: tabs[index].icon)
                            .font(.title2)
                            .foregroundColor(selectedTab == index ? tabs[index].color : NeonTheme.metallicGray)
                            .neonGlow(
                                color: selectedTab == index ? tabs[index].color : .clear,
                                radius: selectedTab == index ? 8 : 0
                            )
                        
                        Text(tabs[index].title)
                            .font(.caption)

                            .foregroundColor(selectedTab == index ? tabs[index].color : NeonTheme.metallicGray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(selectedTab == index ? tabs[index].color.opacity(0.1) : Color.clear)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(selectedTab == index ? tabs[index].color.opacity(0.5) : Color.clear, lineWidth: 1)
                            )
                    )
                }
                .animation(.easeInOut(duration: 0.3), value: selectedTab)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(NeonTheme.darkNavyBlack.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 30)
                        .stroke(NeonTheme.silver.opacity(0.3), lineWidth: 1)
                )
                .neonGlow(color: NeonTheme.silver, radius: 5)
        )
        .padding(.horizontal, 20)
    }
}

#Preview {
    MainMenuView()
}