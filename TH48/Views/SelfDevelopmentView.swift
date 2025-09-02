//
//  SelfDevelopmentView.swift
//  TH48
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct SelfDevelopmentView: View {
    @State private var dailyChallenges: [DailyChallenge] = []
    @State private var completedChallenges = Set<String>()
    @State private var motivationalQuote = ""
    @State private var progressPercentage: Double = 0
    @State private var showReflection = false
    @State private var reflectionText = ""
    
    let motivationalQuotes = [
        "Level up your skills!",
        "Every challenge makes you stronger!",
        "Glow brighter with each step!",
        "Your potential is limitless!",
        "Transform challenges into victories!",
        "Neon dreams become reality!",
        "Power up your mindset!"
    ]
    
    var body: some View {
        ZStack {
            NeonTheme.darkNavyBlack
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    VStack(spacing: 10) {
                        Text("SELF DEVELOPMENT")
                            .font(.title)

                            .foregroundColor(NeonTheme.primaryText)
                            .neonGlow(color: NeonTheme.emeraldGreen, radius: 12)
                        
                        Text(motivationalQuote)
                            .font(.subheadline)
                            .foregroundColor(NeonTheme.vibrantTurquoise)
                            .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 8)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Progress bar
                    VStack(spacing: 12) {
                        HStack {
                            Text("Daily Progress")
                                .font(.headline)
                                .foregroundColor(NeonTheme.primaryText)
                            
                            Spacer()
                            
                            Text("\(Int(progressPercentage))%")
                                .font(.headline)
                                .foregroundColor(NeonTheme.emeraldGreen)
                                .neonGlow(color: NeonTheme.emeraldGreen, radius: 8)
                        }
                        
                        NeonProgressBar(progress: progressPercentage / 100.0)
                    }
                    .padding(.horizontal, 20)
                    
                    // Daily challenges
                    VStack(spacing: 15) {
                        Text("Today's Challenges")
                            .font(.title2)

                            .foregroundColor(NeonTheme.primaryText)
                            .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 10)
                        
                        ForEach(dailyChallenges) { challenge in
                            ChallengeCard(
                                challenge: challenge,
                                isCompleted: completedChallenges.contains(challenge.id),
                                onComplete: {
                                    completeChallenge(challenge.id)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Reflection section
                    VStack(spacing: 15) {
                        Text("Daily Reflection")
                            .font(.title2)

                            .foregroundColor(NeonTheme.primaryText)
                            .neonGlow(color: NeonTheme.neonBlue, radius: 10)
                        
                        Button("Write Reflection") {
                            showReflection = true
                        }
                        .buttonStyle(NeonButtonStyle(color: NeonTheme.neonBlue))
                        
                        if !reflectionText.isEmpty {
                            Text("Today's Reflection:")
                                .font(.headline)
                                .foregroundColor(NeonTheme.vibrantTurquoise)
                            
                            Text(reflectionText)
                                .font(.body)
                                .foregroundColor(NeonTheme.secondaryText)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 15)
                                        .fill(NeonTheme.deepMidnightBlue.opacity(0.6))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 15)
                                                .stroke(NeonTheme.neonBlue.opacity(0.5), lineWidth: 1)
                                        )
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 50)
                }
            }
        }
        .onAppear {
            loadDailyChallenges()
            loadProgress()
            motivationalQuote = motivationalQuotes.randomElement() ?? "Level up your skills!"
        }
        .sheet(isPresented: $showReflection) {
            ReflectionSheet(reflectionText: $reflectionText)
        }
    }
    
    private func loadDailyChallenges() {
        dailyChallenges = [
            DailyChallenge(
                id: "morning_routine",
                title: "Morning Energy Boost",
                description: "Complete a 5-minute morning routine",
                points: 20,
                icon: "sun.max.fill"
            ),
            DailyChallenge(
                id: "mindful_moment",
                title: "Mindful Moment",
                description: "Take 3 deep breaths and focus on the present",
                points: 15,
                icon: "leaf.fill"
            ),
            DailyChallenge(
                id: "learning_goal",
                title: "Learn Something New",
                description: "Spend 10 minutes learning a new skill",
                points: 25,
                icon: "brain.head.profile"
            ),
            DailyChallenge(
                id: "gratitude_practice",
                title: "Gratitude Practice",
                description: "Write down 3 things you're grateful for",
                points: 20,
                icon: "heart.fill"
            )
        ]
        
        // Load completed challenges from UserDefaults
        if let saved = UserDefaults.standard.array(forKey: "completedChallenges") as? [String] {
            completedChallenges = Set(saved)
        }
    }
    
    private func loadProgress() {
        let completed = completedChallenges.count
        let total = dailyChallenges.count
        progressPercentage = total > 0 ? Double(completed) / Double(total) * 100 : 0
    }
    
    private func completeChallenge(_ challengeId: String) {
        completedChallenges.insert(challengeId)
        UserDefaults.standard.set(Array(completedChallenges), forKey: "completedChallenges")
        
        // Update progress
        loadProgress()
        
        // Add points to total score
        if let challenge = dailyChallenges.first(where: { $0.id == challengeId }) {
            let currentScore = UserDefaults.standard.integer(forKey: "totalGameScore")
            UserDefaults.standard.set(currentScore + challenge.points, forKey: "totalGameScore")
        }
    }
}

struct DailyChallenge: Identifiable {
    let id: String
    let title: String
    let description: String
    let points: Int
    let icon: String
}

struct ChallengeCard: View {
    let challenge: DailyChallenge
    let isCompleted: Bool
    let onComplete: () -> Void
    
    var body: some View {
        HStack(spacing: 15) {
            // Icon
            Image(systemName: challenge.icon)
                .font(.title2)
                .foregroundColor(isCompleted ? NeonTheme.emeraldGreen : NeonTheme.vibrantTurquoise)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(isCompleted ? NeonTheme.emeraldGreen.opacity(0.2) : NeonTheme.vibrantTurquoise.opacity(0.2))
                )
                .neonGlow(
                    color: isCompleted ? NeonTheme.emeraldGreen : NeonTheme.vibrantTurquoise,
                    radius: 8
                )
            
            // Content
            VStack(alignment: .leading, spacing: 5) {
                Text(challenge.title)
                    .font(.headline)
                    .foregroundColor(NeonTheme.primaryText)
                
                Text(challenge.description)
                    .font(.subheadline)
                    .foregroundColor(NeonTheme.secondaryText)
                
                Text("+\(challenge.points) points")
                    .font(.caption)
                    .foregroundColor(NeonTheme.emeraldGreen)
            }
            
            Spacer()
            
            // Complete button
            if !isCompleted {
                Button("Complete") {
                    onComplete()
                }
                .buttonStyle(NeonButtonStyle(color: NeonTheme.emeraldGreen))
                .font(.caption)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(NeonTheme.emeraldGreen)
                    .neonGlow(color: NeonTheme.emeraldGreen, radius: 8)
            }
        }
        .padding(15)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(NeonTheme.deepMidnightBlue.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(
                            isCompleted ? NeonTheme.emeraldGreen.opacity(0.5) : NeonTheme.vibrantTurquoise.opacity(0.3),
                            lineWidth: 1
                        )
                )
        )
        .opacity(isCompleted ? 0.7 : 1.0)
    }
}

struct NeonProgressBar: View {
    let progress: Double
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 10)
                    .fill(NeonTheme.deepMidnightBlue)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(NeonTheme.silver.opacity(0.3), lineWidth: 1)
                    )
                
                // Progress fill
                RoundedRectangle(cornerRadius: 10)
                    .fill(NeonTheme.buttonGradient)
                    .frame(width: geometry.size.width * animatedProgress)
                    .neonGlow(color: NeonTheme.vibrantTurquoise, radius: 8)
            }
        }
        .frame(height: 20)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { newValue in
            withAnimation(.easeInOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

struct ReflectionSheet: View {
    @Binding var reflectionText: String
    @Environment(\.presentationMode) var presentationMode
    @State private var tempText = ""
    
    var body: some View {
        ZStack {
            NeonTheme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("Daily Reflection")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(NeonTheme.primaryText)
                    .neonGlow(color: NeonTheme.neonBlue, radius: 15)
                
                Text("How was your day? What did you learn?")
                    .font(.subheadline)
                    .foregroundColor(NeonTheme.secondaryText)
                    .multilineTextAlignment(.center)
                
                TextEditor(text: $tempText)
                    .font(.body)
                    .foregroundColor(NeonTheme.primaryText)
                    .background(Color.clear)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(NeonTheme.deepMidnightBlue.opacity(0.8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(NeonTheme.neonBlue.opacity(0.5), lineWidth: 2)
                            )
                    )
                    .frame(height: 200)
                    .padding(.horizontal, 20)
                
                HStack(spacing: 20) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(NeonButtonStyle(color: NeonTheme.metallicGray))
                    
                    Button("Save") {
                        reflectionText = tempText
                        UserDefaults.standard.set(tempText, forKey: "dailyReflection")
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(NeonButtonStyle(color: NeonTheme.neonBlue))
                }
                
                Spacer()
            }
            .padding(.top, 50)
        }
        .onAppear {
            tempText = reflectionText
        }
    }
}

#Preview {
    SelfDevelopmentView()
}