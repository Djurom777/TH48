//
//  EntertainmentView.swift
//  TH48
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct EntertainmentView: View {
    @State private var triviaCards: [TriviaCard] = []
    @State private var currentQuiz: QuizQuestion?
    @State private var showQuiz = false
    @State private var quizScore = 0
    @State private var selectedAnswer: String?
    @State private var showAnswer = false
    @State private var waveAnimation = false
    
    var body: some View {
        ZStack {
            NeonTheme.darkNavyBlack
                .ignoresSafeArea()
            
            // Background wave animation
            WaveAnimation(isAnimating: $waveAnimation)
            
            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    VStack(spacing: 10) {
                        Text("ENTERTAINMENT")
                            .font(.title)

                            .foregroundColor(NeonTheme.primaryText)
                            .neonGlow(color: NeonTheme.electricRed, radius: 12)
                        
                        Text("Discover amazing facts and test your knowledge!")
                            .font(.subheadline)
                            .foregroundColor(NeonTheme.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Quick quiz section
                    VStack(spacing: 15) {
                        Text("Quick Quiz")
                            .font(.title2)

                            .foregroundColor(NeonTheme.vibrantTurquoise)
                            .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 10)
                        
                        if let quiz = currentQuiz {
                            QuizCard(
                                quiz: quiz,
                                selectedAnswer: $selectedAnswer,
                                showAnswer: $showAnswer,
                                onAnswerSelected: { answer in
                                    selectedAnswer = answer
                                    showAnswer = true
                                    
                                    if answer == quiz.correctAnswer {
                                        quizScore += 10
                                    }
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                        loadNewQuiz()
                                        selectedAnswer = nil
                                        showAnswer = false
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Trivia cards
                    VStack(spacing: 15) {
                        Text("Fun Facts")
                            .font(.title2)

                            .foregroundColor(NeonTheme.primaryText)
                            .neonGlow(color: NeonTheme.vividOrange, radius: 10)
                        
                        LazyVStack(spacing: 15) {
                            ForEach(triviaCards) { card in
                                TriviaCardView(card: card)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 50)
                }
            }
        }
        .onAppear {
            loadTriviaCards()
            loadNewQuiz()
            waveAnimation = true
        }
    }
    
    private func loadTriviaCards() {
        triviaCards = [
            TriviaCard(
                id: "space",
                title: "Space Wonder",
                fact: "A day on Venus is longer than its year! Venus rotates so slowly that one day (243 Earth days) is longer than one year (225 Earth days).",
                category: "Science"
            ),
            TriviaCard(
                id: "ocean",
                title: "Ocean Mystery",
                fact: "We know more about the surface of Mars than we do about our own ocean floors. Less than 5% of the ocean has been explored!",
                category: "Nature"
            ),
            TriviaCard(
                id: "brain",
                title: "Brain Power",
                fact: "Your brain uses about 20% of your body's total energy, even though it only weighs about 2% of your total body weight.",
                category: "Biology"
            ),
            TriviaCard(
                id: "history",
                title: "Ancient Tech",
                fact: "The Great Wall of China isn't visible from space with the naked eye, despite popular belief. This is one of the most common misconceptions!",
                category: "History"
            )
        ]
    }
    
    private func loadNewQuiz() {
        let quizQuestions = [
            QuizQuestion(
                question: "Which planet is closest to the Sun?",
                options: ["Venus", "Mercury", "Earth", "Mars"],
                correctAnswer: "Mercury"
            ),
            QuizQuestion(
                question: "What is the largest mammal in the world?",
                options: ["Elephant", "Blue Whale", "Giraffe", "Hippopotamus"],
                correctAnswer: "Blue Whale"
            ),
            QuizQuestion(
                question: "How many continents are there?",
                options: ["5", "6", "7", "8"],
                correctAnswer: "7"
            ),
            QuizQuestion(
                question: "What is the hardest natural substance?",
                options: ["Gold", "Iron", "Diamond", "Platinum"],
                correctAnswer: "Diamond"
            )
        ]
        
        currentQuiz = quizQuestions.randomElement()
    }
}

struct TriviaCard: Identifiable {
    let id: String
    let title: String
    let fact: String
    let category: String
}

struct QuizQuestion {
    let question: String
    let options: [String]
    let correctAnswer: String
}

struct TriviaCardView: View {
    let card: TriviaCard
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(card.title)
                        .font(.headline)
                        .foregroundColor(NeonTheme.primaryText)
                    
                    Text(card.category)
                        .font(.caption)
                        .foregroundColor(NeonTheme.vividOrange)
                        .neonGlow(color: NeonTheme.vividOrange, radius: 5)
                }
                
                Spacer()
                
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundColor(NeonTheme.vibrantTurquoise)
                    .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 5)
            }
            
            if isExpanded {
                Text(card.fact)
                    .font(.body)
                    .foregroundColor(NeonTheme.secondaryText)
                    .transition(.opacity.combined(with: .slide))
            }
        }
        .padding(15)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(NeonTheme.deepMidnightBlue.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(NeonTheme.vividOrange.opacity(0.3), lineWidth: 1)
                )
        )
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.3)) {
                isExpanded.toggle()
            }
        }
    }
}

struct QuizCard: View {
    let quiz: QuizQuestion
    @Binding var selectedAnswer: String?
    @Binding var showAnswer: Bool
    let onAnswerSelected: (String) -> Void
    
    var body: some View {
        VStack(spacing: 15) {
            Text(quiz.question)
                .font(.headline)
                .foregroundColor(NeonTheme.primaryText)
                .multilineTextAlignment(.center)
                .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 8)
            
            VStack(spacing: 10) {
                ForEach(quiz.options, id: \.self) { option in
                    Button(option) {
                        onAnswerSelected(option)
                    }
                    .buttonStyle(QuizButtonStyle(
                        option: option,
                        selectedAnswer: selectedAnswer,
                        correctAnswer: quiz.correctAnswer,
                        showAnswer: showAnswer
                    ))
                    .disabled(showAnswer)
                }
            }
            
            if showAnswer {
                Text(selectedAnswer == quiz.correctAnswer ? "Correct! +10 points" : "Wrong answer. The correct answer is \(quiz.correctAnswer)")
                    .font(.subheadline)
                    .foregroundColor(selectedAnswer == quiz.correctAnswer ? NeonTheme.emeraldGreen : NeonTheme.electricRed)
                    .neonGlow(
                        color: selectedAnswer == quiz.correctAnswer ? NeonTheme.emeraldGreen : NeonTheme.electricRed,
                        radius: 8
                    )
                    .transition(.opacity)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(NeonTheme.deepMidnightBlue.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(NeonTheme.vibrantTurquoise, lineWidth: 2)
                )
                .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 10)
        )
    }
}

struct QuizButtonStyle: ButtonStyle {
    let option: String
    let selectedAnswer: String?
    let correctAnswer: String
    let showAnswer: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        let isSelected = selectedAnswer == option
        let isCorrect = option == correctAnswer
        let isWrong = showAnswer && isSelected && !isCorrect
        
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(
                        showAnswer ? (isCorrect ? NeonTheme.emeraldGreen.opacity(0.3) : 
                                     isWrong ? NeonTheme.electricRed.opacity(0.3) : 
                                     NeonTheme.deepMidnightBlue.opacity(0.6)) :
                        NeonTheme.deepMidnightBlue.opacity(0.6)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(
                                showAnswer ? (isCorrect ? NeonTheme.emeraldGreen : 
                                             isWrong ? NeonTheme.electricRed : 
                                             NeonTheme.silver.opacity(0.3)) :
                                NeonTheme.silver.opacity(0.3),
                                lineWidth: 1
                            )
                    )
            )
            .foregroundColor(NeonTheme.primaryText)
            .font(.body)
            .neonGlow(
                color: showAnswer ? (isCorrect ? NeonTheme.emeraldGreen : 
                                   isWrong ? NeonTheme.electricRed : .clear) : .clear,
                radius: showAnswer ? 8 : 0
            )
    }
}

struct WaveAnimation: View {
    @Binding var isAnimating: Bool
    @State private var phase: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width
                let height = geometry.size.height
                let waveHeight: CGFloat = 30
                
                path.move(to: CGPoint(x: 0, y: height * 0.7))
                
                for x in stride(from: 0, through: width, by: 1) {
                    let relativeX = x / width
                    let sine = sin((relativeX + phase) * 4 * .pi)
                    let y = height * 0.7 + sine * waveHeight
                    path.addLine(to: CGPoint(x: x, y: y))
                }
                
                path.addLine(to: CGPoint(x: width, y: height))
                path.addLine(to: CGPoint(x: 0, y: height))
                path.closeSubpath()
            }
            .fill(NeonTheme.vibrantTurquoise.opacity(0.1))
            .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 5)
        }
        .onAppear {
            if isAnimating {
                withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
        }
    }
}

#Preview {
    EntertainmentView()
}