//
//  SpinMatchGame.swift
//  TH48
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct SpinMatchGame: View {
    @Binding var isPresented: Bool
    let onScoreUpdate: (Int) -> Void
    
    @State private var score = 0
    @State private var moves = 20
    @State private var gameRunning = false
    @State private var gameGrid: [[String]] = []
    @State private var rotationAngles: [[Double]] = []
    @State private var showGameOver = false
    @State private var selectedPosition: GridPosition?
    @State private var matchAnimation = false
    
    let symbols = ["◆", "◇", "▲", "△", "●", "○"]
    let gridSize = 4
    
    var body: some View {
        ZStack {
            NeonTheme.backgroundGradient
                .ignoresSafeArea()
            
            if gameRunning {
                gameContent
            } else {
                gameStartScreen
            }
            
            if showGameOver {
                gameOverOverlay
            }
        }
    }
    
    private var gameContent: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                VStack(alignment: .leading) {
                    Text("Score: \(score)")
                        .font(.headline)
                        .foregroundColor(NeonTheme.emeraldGreen)
                        .neonGlow(color: NeonTheme.emeraldGreen, radius: 8)
                    
                    Text("Moves: \(moves)")
                        .font(.headline)
                        .foregroundColor(moves <= 5 ? NeonTheme.electricRed : NeonTheme.primaryText)
                        .neonGlow(color: moves <= 5 ? NeonTheme.electricRed : NeonTheme.primaryText, radius: 8)
                }
                
                Spacer()
                
                Button("Exit") {
                    stopGame()
                    isPresented = false
                }
                .buttonStyle(NeonButtonStyle(color: NeonTheme.metallicGray))
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            
            // Game grid
            VStack(spacing: 8) {
                ForEach(0..<gridSize, id: \.self) { row in
                    HStack(spacing: 8) {
                        ForEach(0..<gridSize, id: \.self) { col in
                            gameCell(row: row, col: col)
                        }
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(NeonTheme.deepMidnightBlue.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(NeonTheme.vibrantTurquoise, lineWidth: 2)
                    )
                    .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 10)
            )
            
            // Instructions
            Text("Tap symbols to rotate them. Match 3 in a row to score!")
                .font(.subheadline)
                .foregroundColor(NeonTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
    
    private func gameCell(row: Int, col: Int) -> some View {
        Button(action: {
            rotateSymbol(row: row, col: col)
        }) {
            Text(gameGrid[row][col])
                .font(.title)
                .foregroundColor(NeonTheme.primaryText)
                .frame(width: 60, height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(NeonTheme.darkNavyBlack)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    selectedPosition?.row == row && selectedPosition?.col == col 
                                    ? NeonTheme.vibrantTurquoise 
                                    : NeonTheme.silver.opacity(0.5),
                                    lineWidth: 2
                                )
                        )
                )
                .neonGlow(
                    color: selectedPosition?.row == row && selectedPosition?.col == col 
                    ? NeonTheme.vibrantTurquoise 
                    : NeonTheme.silver,
                    radius: selectedPosition?.row == row && selectedPosition?.col == col ? 8 : 3
                )
                .rotationEffect(.degrees(rotationAngles[row][col]))
                .scaleEffect(matchAnimation && selectedPosition?.row == row && selectedPosition?.col == col ? 1.2 : 1.0)
                .animation(.easeInOut(duration: 0.3), value: rotationAngles[row][col])
                .animation(.easeInOut(duration: 0.2), value: matchAnimation)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var gameStartScreen: some View {
        VStack(spacing: 30) {
            Text("SPIN MATCH")
                .font(.largeTitle)

                .foregroundColor(NeonTheme.primaryText)
                .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 20)
            
            VStack(spacing: 15) {
                Text("How to Play:")
                    .font(.title2)
                    .foregroundColor(NeonTheme.vibrantTurquoise)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("• Tap symbols to rotate them")
                    Text("• Match 3 symbols in a row (horizontal/vertical)")
                    Text("• Each match = +50 points")
                    Text("• You have 20 moves to get the highest score")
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
                Text("GAME COMPLETE")
                    .font(.largeTitle)
    
                    .foregroundColor(NeonTheme.vibrantTurquoise)
                    .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 20)
                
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
        initializeGrid()
        gameRunning = true
        showGameOver = false
    }
    
    private func stopGame() {
        gameRunning = false
    }
    
    private func resetGame() {
        score = 0
        moves = 20
        showGameOver = false
        selectedPosition = nil
        matchAnimation = false
    }
    
    private func initializeGrid() {
        gameGrid = []
        rotationAngles = []
        
        for _ in 0..<gridSize {
            var row: [String] = []
            var angleRow: [Double] = []
            for _ in 0..<gridSize {
                row.append(symbols.randomElement() ?? "◆")
                angleRow.append(0)
            }
            gameGrid.append(row)
            rotationAngles.append(angleRow)
        }
    }
    
    private func rotateSymbol(row: Int, col: Int) {
        guard moves > 0 else { return }
        
        selectedPosition = GridPosition(row: row, col: col)
        
        withAnimation(.easeInOut(duration: 0.3)) {
            rotationAngles[row][col] += 90
        }
        
        // Cycle through symbols
        let currentIndex = symbols.firstIndex(of: gameGrid[row][col]) ?? 0
        let nextIndex = (currentIndex + 1) % symbols.count
        gameGrid[row][col] = symbols[nextIndex]
        
        moves -= 1
        
        // Check for matches after a brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            checkForMatches()
            
            if moves <= 0 {
                endGame()
            }
        }
    }
    
    private func checkForMatches() {
        var foundMatch = false
        
        // Check horizontal matches
        for row in 0..<gridSize {
            for col in 0..<(gridSize-2) {
                if gameGrid[row][col] == gameGrid[row][col+1] && 
                   gameGrid[row][col] == gameGrid[row][col+2] {
                    foundMatch = true
                    score += 50
                    // Highlight match
                    highlightMatch(positions: [
                        GridPosition(row: row, col: col),
                        GridPosition(row: row, col: col+1),
                        GridPosition(row: row, col: col+2)
                    ])
                }
            }
        }
        
        // Check vertical matches
        for col in 0..<gridSize {
            for row in 0..<(gridSize-2) {
                if gameGrid[row][col] == gameGrid[row+1][col] && 
                   gameGrid[row][col] == gameGrid[row+2][col] {
                    foundMatch = true
                    score += 50
                    // Highlight match
                    highlightMatch(positions: [
                        GridPosition(row: row, col: col),
                        GridPosition(row: row+1, col: col),
                        GridPosition(row: row+2, col: col)
                    ])
                }
            }
        }
        
        if foundMatch {
            withAnimation(.easeInOut(duration: 0.5)) {
                matchAnimation = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                matchAnimation = false
            }
        }
    }
    
    private func highlightMatch(positions: [GridPosition]) {
        // Visual feedback for matches
        for position in positions {
            selectedPosition = position
        }
    }
    
    private func endGame() {
        stopGame()
        onScoreUpdate(score)
        showGameOver = true
    }
}

struct GridPosition: Equatable {
    let row: Int
    let col: Int
}

#Preview {
    SpinMatchGame(isPresented: .constant(true), onScoreUpdate: { _ in })
}