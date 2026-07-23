import Combine
import Foundation
import SwiftUI

enum PetMood: String {
    case sleeping
    case drowsy
    case hungry
    case happy
    case stuffed
    case playing
}

struct FallingSnack: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    let emoji: String
    let speed: CGFloat
}

/// Snorlax virtual pet state for the notch island.
final class SnorlaxPet: ObservableObject {
    @Published var hunger: Double = 55
    @Published var happiness: Double = 70
    @Published var sleepiness: Double = 85
    @Published var mood: PetMood = .sleeping
    @Published var line: String = "Zzz… five more minutes…"
    @Published var snorePhase: Double = 0
    @Published var bellyBounce: CGFloat = 1
    @Published var isPlaying = false
    @Published var snacks: [FallingSnack] = []
    @Published var score = 0
    @Published var gameSecondsLeft = 0
    @Published var totalFed = 0
    @Published var highScore = UserDefaults.standard.integer(forKey: "myislandpet.highScore")

    private var tick: AnyCancellable?
    private var gameTick: AnyCancellable?
    private var frameCounter = 0

    private let linePool = [
        "Zzz… building can wait… naps cannot.",
        "If you can dream it… I can sleep through it.",
        "Feed me and I’ll believe in your app idea.",
        "Teachers who ship > teachers who only slide.",
        "One snack = one tiny victory.",
        "I’m not lazy. I’m energy-efficient.",
        "Hover me. I’m your island buddy.",
        "Code is cool. Berries are cooler.",
    ]

    init() {
        startLifeLoop()
        refreshMood(announce: false)
    }

    deinit {
        tick?.cancel()
        gameTick?.cancel()
    }

    private func startLifeLoop() {
        tick = Timer.publish(every: 0.8, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.lifeTick()
            }
    }

    private func lifeTick() {
        snorePhase += 1
        if !isPlaying {
            hunger = min(100, hunger + 0.35)
            happiness = max(0, happiness - 0.12)
            sleepiness = min(100, sleepiness + 0.2)
            refreshMood(announce: false)
        }
    }

    func feed() {
        guard !isPlaying else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
            bellyBounce = 1.12
            hunger = max(0, hunger - 22)
            happiness = min(100, happiness + 10)
            sleepiness = min(100, sleepiness + 6)
            totalFed += 1
        }
        line = ["Om nom nom…", "Berry accepted.", "More please…", "That hit different."].randomElement()!
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                self?.bellyBounce = 1
            }
        }
        refreshMood(announce: false)
    }

    func pet() {
        guard !isPlaying else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            happiness = min(100, happiness + 14)
            sleepiness = max(0, sleepiness - 8)
            bellyBounce = 1.08
        }
        line = [
            "Purr… wait, Snorlax don’t purr.",
            "Soft belly privilege.",
            "Okay that was nice.",
            "Don’t stop. Or do. I’ll nap either way.",
        ].randomElement()!
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            withAnimation { self?.bellyBounce = 1 }
        }
        refreshMood(announce: false)
    }

    func wakeOrSleep() {
        guard !isPlaying else { return }
        if mood == .sleeping || mood == .drowsy {
            sleepiness = max(10, sleepiness - 35)
            happiness = min(100, happiness + 5)
            line = "Fine. I’m up. Barely."
        } else {
            sleepiness = min(100, sleepiness + 40)
            line = "Back to the dream world… 💤"
        }
        refreshMood(announce: false)
    }

    func startSnackGame() {
        guard !isPlaying else { return }
        isPlaying = true
        mood = .playing
        score = 0
        snacks = []
        frameCounter = 0
        gameSecondsLeft = 12
        line = "Catch the snacks! Tap berries!"

        gameTick?.cancel()
        gameTick = Timer.publish(every: 0.05, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.gameFrame()
            }
    }

    private func gameFrame() {
        if Int.random(in: 0...18) == 0 {
            let emojis = ["🍎", "🫐", "🍌", "🍑", "🍇"]
            snacks.append(FallingSnack(
                x: CGFloat.random(in: 0.08...0.92),
                y: -0.05,
                emoji: emojis.randomElement()!,
                speed: CGFloat.random(in: 0.012...0.022)
            ))
        }

        for i in snacks.indices {
            snacks[i].y += snacks[i].speed
        }
        snacks.removeAll { $0.y > 1.08 }

        frameCounter += 1
        if frameCounter >= 20 {
            frameCounter = 0
            gameSecondsLeft -= 1
            if gameSecondsLeft <= 0 {
                endSnackGame()
            }
        }
    }

    func catchSnack(_ id: UUID) {
        guard isPlaying else { return }
        snacks.removeAll { $0.id == id }
        score += 1
        hunger = max(0, hunger - 4)
        happiness = min(100, happiness + 3)
        withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
            bellyBounce = 1.1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            withAnimation { self?.bellyBounce = 1 }
        }
        line = score % 3 == 0 ? "Nice catch!" : "Nom!"
    }

    var onGameEnded: (() -> Void)?

    private func endSnackGame() {
        gameTick?.cancel()
        gameTick = nil
        isPlaying = false
        snacks = []
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: "myislandpet.highScore")
            line = "New high score: \(score)! Legend."
        } else if score == 0 {
            line = "Zero snacks. Bold strategy."
        } else {
            line = "Caught \(score). Snorlax approves."
        }
        totalFed += score
        refreshMood(announce: false)
        onGameEnded?()
    }

    func randomCheer() {
        line = linePool.randomElement()!
    }

    private func refreshMood(announce: Bool) {
        if isPlaying { return }

        let next: PetMood
        if hunger > 75 {
            next = .hungry
        } else if hunger < 20 && happiness > 60 {
            next = .stuffed
        } else if sleepiness > 70 {
            next = .sleeping
        } else if sleepiness > 45 {
            next = .drowsy
        } else {
            next = .happy
        }

        if next != mood {
            mood = next
            if announce {
                switch next {
                case .hungry: line = "My belly is an empty void."
                case .sleeping: line = "Zzz… five more minutes…"
                case .drowsy: line = "Half awake. Half legend."
                case .happy: line = "Feeling surprisingly productive."
                case .stuffed: line = "Too full to move. Perfect."
                case .playing: break
                }
            }
        }
    }

    var moodLabel: String {
        switch mood {
        case .sleeping: return "SLEEP"
        case .drowsy: return "DROWSY"
        case .hungry: return "HUNGRY"
        case .happy: return "HAPPY"
        case .stuffed: return "STUFFED"
        case .playing: return "PLAY"
        }
    }

    var moodColor: Color {
        switch mood {
        case .sleeping: return Color(red: 0.55, green: 0.72, blue: 0.95)
        case .drowsy: return Color(red: 0.65, green: 0.78, blue: 0.88)
        case .hungry: return Color(red: 1.0, green: 0.55, blue: 0.35)
        case .happy: return Color(red: 0.45, green: 0.85, blue: 0.55)
        case .stuffed: return Color(red: 0.95, green: 0.75, blue: 0.35)
        case .playing: return Color(red: 0.95, green: 0.45, blue: 0.55)
        }
    }
}
