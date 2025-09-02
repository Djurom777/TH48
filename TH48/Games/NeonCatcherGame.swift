//
//  NeonCatcherGame.swift
//  TH48
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct NeonCatcherGame: View {
    @Binding var isPresented: Bool
    let onScoreUpdate: (Int) -> Void
    
    @State private var score = 0
    @State private var lives = 3
    @State private var gameRunning = false
    @State private var fallingIcons: [FallingIcon] = []
    @State private var targetSymbol: String = "♠️"
    @State private var gameTimer: Timer?
    @State private var spawnTimer: Timer?
    @State private var timeRemaining = 30
    @State private var showGameOver = false
    
    let symbols = ["♠️", "♣️", "♦️", "♥️"]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                NeonTheme.backgroundGradient
                    .ignoresSafeArea()
                
                // Game area
                if gameRunning {
                    gameContent(geometry: geometry)
                } else {
                    gameStartScreen
                }
                
                // Game over overlay
                if showGameOver {
                    gameOverOverlay
                }
            }
        }
        .onDisappear {
            stopGame()
        }
    }
    
    private func gameContent(geometry: GeometryProxy) -> some View {
        ZStack {
            // Falling icons
            ForEach(fallingIcons) { icon in
                Text(icon.symbol)
                    .font(.system(size: 40))
                    .position(x: icon.x, y: icon.y)
                    .neonGlow(
                        color: icon.symbol == targetSymbol ? NeonTheme.emeraldGreen : NeonTheme.electricRed,
                        radius: 10
                    )
                    .onTapGesture {
                        catchIcon(icon, geometry: geometry)
                    }
            }
            
            // UI overlay
            VStack {
                // Top HUD
                HStack {
                    VStack(alignment: .leading) {
                        Text("Score: \(score)")
                            .font(.headline)
                            .foregroundColor(NeonTheme.emeraldGreen)
                            .neonGlow(color: NeonTheme.emeraldGreen, radius: 8)
                        
                        Text("Target: \(targetSymbol)")
                            .font(.title2)
                            .foregroundColor(NeonTheme.vibrantTurquoise)
                            .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 10)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Time: \(timeRemaining)")
                            .font(.headline)
                            .foregroundColor(timeRemaining <= 10 ? NeonTheme.electricRed : NeonTheme.primaryText)
                            .neonGlow(color: timeRemaining <= 10 ? NeonTheme.electricRed : NeonTheme.primaryText, radius: 8)
                        
                        HStack {
                            ForEach(0..<lives, id: \.self) { _ in
                                Image(systemName: "heart.fill")
                                    .foregroundColor(NeonTheme.electricRed)
                                    .neonGlow(color: NeonTheme.electricRed, radius: 5)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                Spacer()
                
                // Exit button
                Button("Exit Game") {
                    stopGame()
                    isPresented = false
                }
                .buttonStyle(NeonButtonStyle(color: NeonTheme.metallicGray))
                .padding(.bottom, 30)
            }
        }
    }
    
    private var gameStartScreen: some View {
        VStack(spacing: 30) {
            Text("NEON CATCHER")
                .font(.largeTitle)

                .foregroundColor(NeonTheme.primaryText)
                .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 20)
            
            VStack(spacing: 15) {
                Text("How to Play:")
                    .font(.title2)
                    .foregroundColor(NeonTheme.vibrantTurquoise)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("• Tap only the TARGET symbol")
                    Text("• Avoid wrong symbols (-1 life)")
                    Text("• Catch as many as possible in 30 seconds")
                    Text("• Each correct catch = +10 points")
                }
                .font(.body)
                .foregroundColor(NeonTheme.secondaryText)
            }
            .padding(.horizontal, 40)
            
            Button("START GAME") {
                startGame()
            }
            .buttonStyle(NeonButtonStyle(color: NeonTheme.vibrantTurquoise))
            
            Button("Back to Menu") {
                isPresented = false
            }
            .buttonStyle(NeonButtonStyle(color: NeonTheme.metallicGray))
        }
    }
    
    private var gameOverOverlay: some View {
        ZStack {
            NeonTheme.darkNavyBlack.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("GAME OVER")
                    .font(.largeTitle)
    
                    .foregroundColor(NeonTheme.electricRed)
                    .neonGlow(color: NeonTheme.electricRed, radius: 20)
                
                Text("Final Score: \(score)")
                    .font(.title)
                    .foregroundColor(NeonTheme.emeraldGreen)
                    .neonGlow(color: NeonTheme.emeraldGreen, radius: 15)
                
                HStack(spacing: 20) {
                    Button("Play Again") {
                        resetGame()
                        startGame()
                    }
                    .buttonStyle(NeonButtonStyle(color: NeonTheme.vibrantTurquoise))
                    
                    Button("Exit") {
                        stopGame()
                        isPresented = false
                    }
                    .buttonStyle(NeonButtonStyle(color: NeonTheme.metallicGray))
                }
            }
        }
    }
    
    private func startGame() {
        resetGame()
        gameRunning = true
        showGameOver = false
        targetSymbol = symbols.randomElement() ?? "♠️"
        
        // Game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            timeRemaining -= 1
            if timeRemaining <= 0 {
                endGame()
            }
        }
        
        // Spawn timer
        spawnTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            spawnIcon()
        }
    }
    
    private func stopGame() {
        gameRunning = false
        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        fallingIcons.removeAll()
    }
    
    private func resetGame() {
        score = 0
        lives = 3
        timeRemaining = 30
        fallingIcons.removeAll()
        showGameOver = false
    }
    
    private func endGame() {
        stopGame()
        onScoreUpdate(score)
        showGameOver = true
    }
    
    private func spawnIcon() {
        let newIcon = FallingIcon(
            symbol: symbols.randomElement() ?? "♠️",
            x: CGFloat.random(in: 50...350),
            y: -50
        )
        fallingIcons.append(newIcon)
        
        // Start falling animation
        withAnimation(.linear(duration: 3.0)) {
            if let index = fallingIcons.firstIndex(where: { $0.id == newIcon.id }) {
                fallingIcons[index].y = UIScreen.main.bounds.height + 50
            }
        }
        
        // Remove icon after falling
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            fallingIcons.removeAll { $0.id == newIcon.id }
        }
    }
    
    private func catchIcon(_ icon: FallingIcon, geometry: GeometryProxy) {
        // Remove the caught icon
        fallingIcons.removeAll { $0.id == icon.id }
        
        if icon.symbol == targetSymbol {
            // Correct catch
            score += 10
            // Change target symbol occasionally
            if Int.random(in: 1...100) <= 30 {
                targetSymbol = symbols.randomElement() ?? targetSymbol
            }
        } else {
            // Wrong catch
            lives -= 1
            if lives <= 0 {
                endGame()
            }
        }
    }
}

struct FallingIcon: Identifiable {
    let id = UUID()
    let symbol: String
    var x: CGFloat
    var y: CGFloat
}

#Preview {
    NeonCatcherGame(isPresented: .constant(true), onScoreUpdate: { _ in })
}