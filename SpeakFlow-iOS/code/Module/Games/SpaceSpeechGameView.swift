//
//  SpaceSpeechGameView.swift
//  SpeakFlow-iOS
//
//  A native SwiftUI Speech-Controlled Space Game
//

import SwiftUI
import Speech
internal import Combine

enum GameState {
    case preGame
    case inGame
    case gameOver
}

struct Star: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: CGFloat
    var opacity: Double
}

struct FallingWord: Identifiable {
    let id = UUID()
    let word: String
    var x: CGFloat
    var y: CGFloat
    var speed: CGFloat
    var width: CGFloat = 100
    var height: CGFloat = 40
}

struct Laser: Identifiable {
    let id = UUID()
    let word: String
    var x: CGFloat
    var y: CGFloat
    var speed: CGFloat
}

struct GameExplosion: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var scale: CGFloat = 0.1
    var opacity: Double = 1.0
}

struct SpaceSpeechGameView: View {
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var speechRecognizer = SpeechRecognizerManager()
    
    // Game Loop Timer (60 Hz)
    private let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()
    
    // Game State
    @State private var gameState: GameState = .preGame
    @State private var score: Int = 0
    @State private var lives: Int = 5
    @State private var highScore: Int = 0
    
    // Player Ship Position
    @State private var playerX: CGFloat = 0
    @State private var playerY: CGFloat = 0
    @State private var shipWidth: CGFloat = 64
    
    // Game Entities
    @State private var stars: [Star] = []
    @State private var fallingWords: [FallingWord] = []
    @State private var lasers: [Laser] = []
    @State private var explosions: [GameExplosion] = []
    
    // Spawning controls
    @State private var lastSpawnTime: Date = Date()
    @State private var targetWords = ["Hello", "World", "Moon", "Sun", "Fire", "Rain", "Speech", "Voice", "Flow", "Star"]
    
    // Mic Pulse animation
    @State private var micPulseScale: CGFloat = 1.0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Space Background
                Color.black.ignoresSafeArea()
                
                // Starfield Background
                ForEach(stars) { star in
                    Circle()
                        .fill(Color.white)
                        .frame(width: star.size, height: star.size)
                        .position(x: star.x, y: star.y)
                        .opacity(star.opacity)
                }
                
                switch gameState {
                case .preGame:
                    preGameOverlay(size: geometry.size)
                    
                case .inGame:
                    gamePlayArea(size: geometry.size)
                    
                case .gameOver:
                    gameOverOverlay(size: geometry.size)
                }
            }
            .onReceive(timer) { _ in
                updateFrame(size: geometry.size)
            }
            .onAppear {
                setupStars(in: geometry.size)
                loadHighScore()
                playerX = geometry.size.width / 2
                playerY = geometry.size.height - 100
            }
            .onChange(of: geometry.size) { newSize in
                playerX = newSize.width / 2
                playerY = newSize.height - 100
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Game Setup Helpers
    
    private func setupStars(in size: CGSize) {
        var tempStars: [Star] = []
        for _ in 0..<80 {
            tempStars.append(Star(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 1...3),
                speed: CGFloat.random(in: 1...4),
                opacity: Double.random(in: 0.2...0.8)
            ))
        }
        stars = tempStars
    }
    
    private func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: "spaceGameHighScore")
    }
    
    private func saveHighScore() {
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: "spaceGameHighScore")
        }
    }
    
    private func startGame(size: CGSize) {
        score = 0
        lives = 5
        fallingWords.removeAll()
        lasers.removeAll()
        explosions.removeAll()
        playerX = size.width / 2
        
        // Request Permissions
        Task {
            let granted = await speechRecognizer.requestPermission()
            if granted {
                speechRecognizer.startListening { spokenWord in
                    fireLaserForWord(spokenWord)
                }
            }
        }
        
        withAnimation {
            gameState = .inGame
        }
    }
    
    private func endGame() {
        speechRecognizer.stopListening()
        saveHighScore()
        withAnimation {
            gameState = .gameOver
        }
    }
    
    // MARK: - Voice / Laser logic
    
    private func fireLaserForWord(_ word: String) {
        let cleanWord = word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        // Find if any falling word contains or matches the spoken word
        let matchExists = fallingWords.contains { falling in
            falling.word.lowercased() == cleanWord
        }
        
        if matchExists {
            // Spawn a laser bullet firing from ship towards top
            let laser = Laser(
                word: cleanWord,
                x: playerX,
                y: playerY - 30,
                speed: 12
            )
            lasers.append(laser)
        }
    }
    
    // MARK: - Game Loop logic
    
    private func updateFrame(size: CGSize) {
        // 1. Move stars (always running to keep the space background animated)
        for i in 0..<stars.count {
            stars[i].y += stars[i].speed * 0.5
            if stars[i].y > size.height {
                stars[i].y = 0
                stars[i].x = CGFloat.random(in: 0...size.width)
            }
        }
        
        guard gameState == .inGame else { return }
        
        // 2. Move Lasers
        for i in (0..<lasers.count).reversed() {
            lasers[i].y -= lasers[i].speed
            if lasers[i].y < 0 {
                lasers.remove(at: i)
            }
        }
        
        // 3. Move Falling Words
        for i in (0..<fallingWords.count).reversed() {
            fallingWords[i].y += fallingWords[i].speed
            
            // Check collision with bottom boundary
            if fallingWords[i].y > size.height {
                fallingWords.remove(at: i)
                lives -= 1
                if lives <= 0 {
                    endGame()
                }
                continue
            }
            
            // Check collision with player ship
            let wordRect = CGRect(
                x: fallingWords[i].x - fallingWords[i].width / 2,
                y: fallingWords[i].y - fallingWords[i].height / 2,
                width: fallingWords[i].width,
                height: fallingWords[i].height
            )
            let playerRect = CGRect(
                x: playerX - shipWidth / 2,
                y: playerY - shipWidth / 2,
                width: shipWidth,
                height: shipWidth
            )
            
            if wordRect.intersects(playerRect) {
                fallingWords.remove(at: i)
                endGame()
                return
            }
        }
        
        // 4. Laser and Word collisions
        detectCollisions()
        
        // 5. Spawn new words periodically
        let timeSinceLastSpawn = Date().timeIntervalSince(lastSpawnTime)
        if timeSinceLastSpawn > 3.2 {
            spawnFallingWord(size: size)
        }
    }
    
    private func spawnFallingWord(size: CGSize) {
        guard let randomWord = targetWords.randomElement() else { return }
        let wordWidth = CGFloat(randomWord.count * 12 + 40)
        
        let newWord = FallingWord(
            word: randomWord,
            x: CGFloat.random(in: (wordWidth / 2)...(size.width - wordWidth / 2)),
            y: -50,
            speed: CGFloat.random(in: 1.2...2.2),
            width: wordWidth,
            height: 44
        )
        fallingWords.append(newWord)
        lastSpawnTime = Date()
    }
    
    private func detectCollisions() {
        for lIdx in (0..<lasers.count).reversed() {
            let laser = lasers[lIdx]
            
            for wIdx in (0..<fallingWords.count).reversed() {
                let word = fallingWords[wIdx]
                
                // Match word logic
                if word.word.lowercased() == laser.word {
                    let wordRect = CGRect(
                        x: word.x - word.width / 2,
                        y: word.y - word.height / 2,
                        width: word.width,
                        height: word.height
                    )
                    
                    // Laser bounding box (a small 10x20 rect)
                    let laserRect = CGRect(x: laser.x - 5, y: laser.y - 10, width: 10, height: 20)
                    
                    if wordRect.intersects(laserRect) {
                        // Collision detected!
                        // Spawn explosion
                        let explosion = GameExplosion(x: word.x, y: word.y)
                        explosions.append(explosion)
                        
                        // Remove laser and word
                        lasers.remove(at: lIdx)
                        fallingWords.remove(at: wIdx)
                        
                        // Update score
                        score += 1
                        
                        // Trigger explosion animation
                        triggerExplosionAnimation()
                        break
                    }
                }
            }
        }
    }
    
    private func triggerExplosionAnimation() {
        for idx in 0..<explosions.count {
            withAnimation(.easeOut(duration: 0.5)) {
                explosions[idx].scale = 1.8
                explosions[idx].opacity = 0.0
            }
        }
        
        // Garbage collect old explosions after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            explosions.removeAll { $0.opacity == 0.0 }
        }
    }
    
    // MARK: - Subviews
    
    // 1. Pre Game Screen
    private func preGameOverlay(size: CGSize) -> some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Header Glowing title
            VStack(spacing: 12) {
                Image(systemName: "sparkles.rectangle.stack")
                    .font(.system(size: 64))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppColors.tertiary, AppColors.primary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: AppColors.tertiary.opacity(0.5), radius: 15, x: 0, y: 0)
                
                Text("Voice Shooter")
                    .font(.system(size: 40, weight: .black))
                    .foregroundStyle(.white)
                    .tracking(2.0)
                
                Text("SPEECH THERAPY MINI-GAME")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(AppColors.primaryContainer)
                    .tracking(1.5)
            }
            
            // High score card
            VStack(spacing: 8) {
                Text("HIGH SCORE")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.6))
                
                Text("\(highScore)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                    )
            }
            
            // Tutorial Section
            VStack(alignment: .leading, spacing: 16) {
                Text("HOW TO PLAY:")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppColors.primary)
                
                HStack(spacing: 16) {
                    Image(systemName: "arrow.left.and.right")
                        .font(.system(size: 18))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.white.opacity(0.06), in: Circle())
                    
                    Text("Align ship: Drag the spaceship horizontally at the bottom to position it directly under a falling word.")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.85))
                }
                
                HStack(spacing: 16) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.white.opacity(0.06), in: Circle())
                    
                    Text("Speak to shoot: Say the target word clearly. A laser will fire to blast the matching word!")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.85))
                }
                
                HStack(spacing: 16) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(AppColors.tertiary)
                        .frame(width: 40, height: 40)
                        .background(Color.white.opacity(0.06), in: Circle())
                    
                    Text("Important: You must align your ship underneath the word first, then speak it to shoot successfully.")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.85))
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("VOCABULARY LIST:")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white.opacity(0.5))
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(targetWords, id: \.self) { word in
                                Text(word)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(AppColors.primary.opacity(0.25), in: Capsule())
                            }
                        }
                    }
                }
                .padding(.top, 8)
            }
            .padding(24)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                    )
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            // Buttons
            VStack(spacing: 16) {
                Button {
                    startGame(size: size)
                } label: {
                    Text("START MISSION")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AppColors.primaryButtonHorizontal)
                        .clipShape(Capsule())
                        .shadow(color: AppColors.primary.opacity(0.4), radius: 12, y: 4)
                }
                
                Button("Exit Game") {
                    dismiss()
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // 2. Play Area
    private func gamePlayArea(size: CGSize) -> some View {
        ZStack {
            
            // Render lasers
            ForEach(lasers) { laser in
                RoundedRectangle(cornerRadius: 2)
                    .fill(AppColors.secondaryContainer)
                    .frame(width: 4, height: 20)
                    .shadow(color: AppColors.secondaryContainer, radius: 4)
                    .position(x: laser.x, y: laser.y)
            }
            
            // Render falling words
            ForEach(fallingWords) { word in
                Text(word.word)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.black.opacity(0.75))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(
                                        LinearGradient(
                                            colors: [AppColors.primary, AppColors.tertiary],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.5
                                    )
                            )
                            .shadow(color: AppColors.primary.opacity(0.4), radius: 6)
                    }
                    .position(x: word.x, y: word.y)
            }
            
            // Render explosions
            ForEach(explosions) { explosion in
                ZStack {
                    ForEach(0..<12) { i in
                        let angle = Double(i) * (2.0 * .pi / 12)
                        let distance = 30.0 * explosion.scale
                        Circle()
                            .fill(Color(hex: 0x74E7FF))
                            .frame(width: 6, height: 6)
                            .offset(x: CGFloat(cos(angle) * distance), y: CGFloat(sin(angle) * distance))
                    }
                }
                .position(x: explosion.x, y: explosion.y)
                .opacity(explosion.opacity)
            }
            
            // Render Player Space Ship
            Image(systemName: "airplane") // Native symbol replacing playerShip asset safely
                .font(.system(size: shipWidth))
                .rotationEffect(.degrees(-90)) // Fly upward
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.white, AppColors.primary],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: AppColors.primary.opacity(0.5), radius: 8)
                .position(x: playerX, y: playerY)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            playerX = max(shipWidth / 2, min(size.width - shipWidth / 2, value.location.x))
                        }
                )
            
            // HUD Overlay (Score & Lives)
            VStack {
                HStack {
                    // Score
                    VStack(alignment: .leading, spacing: 4) {
                        Text("SCORE")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white.opacity(0.5))
                        Text("\(score)")
                            .font(.system(size: 24, weight: .black))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    
                    Spacer()
                    
                    // Listening Indicator
                    HStack(spacing: 8) {
                        Circle()
                            .fill(speechRecognizer.isListening ? Color.green : Color.red)
                            .frame(width: 8, height: 8)
                            .scaleEffect(micPulseScale)
                            .onAppear {
                                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                                    micPulseScale = 1.3
                                }
                            }
                        
                        Text(speechRecognizer.isListening ? "LISTENING" : "MIC MUTED")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.06), in: Capsule())
                    
                    Spacer()
                    
                    // Lives
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("LIVES")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white.opacity(0.5))
                        HStack(spacing: 2) {
                            ForEach(0..<5) { idx in
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 12))
                                    .foregroundStyle(idx < lives ? Color.red : Color.white.opacity(0.2))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(.horizontal, 20)
                .padding(.top, 64)
                
                // Show spoken text log
                if !speechRecognizer.recognizedText.isEmpty {
                    Text("\"\(speechRecognizer.recognizedText)\"")
                        .font(.system(size: 15, weight: .medium))
                        .italic()
                        .foregroundStyle(AppColors.secondaryContainer)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.6), in: Capsule())
                        .padding(.top, 12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                Spacer()
            }
        }
    }
    
    // 3. Game Over Screen
    private func gameOverOverlay(size: CGSize) -> some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Header
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 64))
                    .foregroundStyle(AppColors.error)
                    .shadow(color: AppColors.error.opacity(0.4), radius: 10)
                
                Text("Mission Over")
                    .font(.system(size: 40, weight: .black))
                    .foregroundStyle(.white)
                    .tracking(1.0)
                
                Text("YOUR SHIP WAS DESTROYED")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .tracking(1.5)
            }
            
            // Score Board
            VStack(spacing: 20) {
                HStack(spacing: 40) {
                    VStack(spacing: 8) {
                        Text("FINAL SCORE")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.6))
                        
                        Text("\(score)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(AppColors.secondaryContainer)
                    }
                    
                    Rectangle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 1, height: 50)
                    
                    VStack(spacing: 8) {
                        Text("HIGH SCORE")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.6))
                        
                        Text("\(highScore)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                
                if score >= highScore && score > 0 {
                    HStack(spacing: 8) {
                        Text("🏆")
                        Text("NEW HIGH SCORE RECORD!")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(AppColors.tertiaryContainer)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(AppColors.tertiary.opacity(0.2), in: Capsule())
                }
            }
            .padding(32)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                    )
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            // Controls
            VStack(spacing: 16) {
                Button {
                    startGame(size: size)
                } label: {
                    Text("RESTART MISSION")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AppColors.primaryButtonHorizontal)
                        .clipShape(Capsule())
                        .shadow(color: AppColors.primary.opacity(0.3), radius: 10, y: 4)
                }
                
                Button("Exit to Dashboard") {
                    dismiss()
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(AppColors.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.white.opacity(0.1))
                .clipShape(Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    SpaceSpeechGameView()
}
