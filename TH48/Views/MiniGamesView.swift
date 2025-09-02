//
//  MiniGamesView.swift
//  TH48
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct MiniGamesView: View {
    @State private var showNeonCatcher = false
    @State private var showSpinMatch = false
    @State private var totalScore = UserDefaults.standard.integer(forKey: "totalGameScore")
    
    var body: some View {
        ZStack {
            NeonTheme.darkNavyBlack
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 10) {
                    Text("MINI GAMES")
                        .font(.title)

                        .foregroundColor(NeonTheme.primaryText)
                        .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 12)
                    
                    Text("Total Score: \(totalScore)")
                        .font(.headline)
                        .foregroundColor(NeonTheme.emeraldGreen)
                        .neonGlow(color: NeonTheme.emeraldGreen, radius: 8)
                }
                .padding(.top, 20)
                
                // Game cards
                VStack(spacing: 20) {
                    // Neon Catcher Game Card
                    GameCard(
                        title: "Neon Catcher",
                        description: "Catch falling neon symbols before they disappear!",
                        icon: "hand.tap.fill",
                        gradient: NeonTheme.buttonGradient,
                        action: { showNeonCatcher = true }
                    )
                    
                    // Spin Match Game Card
                    GameCard(
                        title: "Spin Match",
                        description: "Rotate and match glowing symbols to score big!",
                        icon: "arrow.triangle.2.circlepath",
                        gradient: NeonTheme.accentGradient,
                        action: { showSpinMatch = true }
                    )
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
        }
        .fullScreenCover(isPresented: $showNeonCatcher) {
            NeonCatcherGame(isPresented: $showNeonCatcher, onScoreUpdate: updateTotalScore)
        }
        .fullScreenCover(isPresented: $showSpinMatch) {
            SpinMatchGame(isPresented: $showSpinMatch, onScoreUpdate: updateTotalScore)
        }
        .onAppear {
            totalScore = UserDefaults.standard.integer(forKey: "totalGameScore")
        }
    }
    
    private func updateTotalScore(_ newScore: Int) {
        totalScore += newScore
        UserDefaults.standard.set(totalScore, forKey: "totalGameScore")
    }
}

struct GameCard: View {
    let title: String
    let description: String
    let icon: String
    let gradient: LinearGradient
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                // Icon
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(NeonTheme.primaryText)
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(gradient)
                    )
                    .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 8)
                
                // Content
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.headline)

                        .foregroundColor(NeonTheme.primaryText)
                    
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(NeonTheme.secondaryText)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(NeonTheme.vibrantTurquoise)
                    .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 5)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(NeonTheme.deepMidnightBlue.opacity(0.8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(gradient, lineWidth: 2)
                    )
            )
            .neonGlow(color: NeonTheme.vibrantTurquoise, radius: isPressed ? 15 : 8)
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

#Preview {
    MiniGamesView()
}