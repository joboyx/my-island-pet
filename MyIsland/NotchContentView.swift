import SwiftUI

/// Collapsed notch wings + expanded Snorlax pet tray.
struct NotchContentView: View {
    @ObservedObject var viewModel: NotchViewModel
    @ObservedObject var pet: SnorlaxPet

    private var topRadius: CGFloat { viewModel.isExpanded ? 19 : 6 }
    private var bottomRadius: CGFloat { viewModel.isExpanded ? 24 : 14 }

    var body: some View {
        GeometryReader { _ in
            ZStack(alignment: .top) {
                if viewModel.isExpanded {
                    NotchShape(topCornerRadius: topRadius, bottomCornerRadius: bottomRadius)
                        .fill(Color.black)
                        .overlay(
                            NotchShape(topCornerRadius: topRadius, bottomCornerRadius: bottomRadius)
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            pet.moodColor.opacity(0.55),
                                            Color(red: 0.25, green: 0.55, blue: 0.55).opacity(0.25),
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                        .shadow(color: pet.moodColor.opacity(0.22), radius: 12, y: 6)
                        .padding(.horizontal, viewModel.shadowPadding)
                }

                Group {
                    if viewModel.isExpanded {
                        expandedContent
                            .padding(.top, viewModel.notchHeight + 4)
                            .padding(.bottom, bottomRadius + 2)
                    } else {
                        collapsedContent
                    }
                }
                .padding(.horizontal, viewModel.isExpanded ? viewModel.shadowPadding + topRadius + 4 : 0)
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.isExpanded)
        }
    }

    // MARK: - Collapsed

    var collapsedContent: some View {
        HStack(spacing: 0) {
            HStack(spacing: 5) {
                SnorlaxView(
                    mood: pet.mood,
                    snorePhase: pet.snorePhase,
                    bellyScale: 1,
                    compact: true
                )
                .scaleEffect(0.42)
                .frame(width: 28, height: 22)
                .clipped()

                Text("Snorlax")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.72))
            }
            .frame(maxWidth: .infinity, alignment: .center)

            Color.clear.frame(width: max(40, viewModel.notchWidth - 30))

            HStack(spacing: 4) {
                Circle()
                    .fill(pet.moodColor)
                    .frame(width: 6, height: 6)
                    .shadow(color: pet.moodColor.opacity(0.8), radius: 3)
                Text(pet.moodLabel)
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .foregroundColor(pet.moodColor)
            }
            .fixedSize()
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .clipShape(NotchShape(topCornerRadius: 6, bottomCornerRadius: 14))
    }

    // MARK: - Expanded

    var expandedContent: some View {
        ZStack {
            // Atmosphere
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.14, blue: 0.16),
                    Color.black,
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .opacity(0.001) // keep layout; shape already black

            VStack(spacing: 8) {
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 6) {
                        SnorlaxView(
                            mood: pet.mood,
                            snorePhase: pet.snorePhase,
                            bellyScale: pet.bellyBounce
                        )

                        Text(pet.isPlaying ? "CATCH!" : pet.moodLabel)
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .foregroundColor(pet.moodColor)
                            .tracking(1.2)
                    }
                    .frame(width: 130)

                    VStack(alignment: .leading, spacing: 8) {
                        speechBubble

                        if pet.isPlaying {
                            gameHUD
                        } else {
                            statsRow
                            actionRow
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if pet.isPlaying {
                    snackArena
                } else {
                    footerHint
                }
            }
            .padding(.horizontal, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var speechBubble: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(pet.line)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.92))
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button(action: { pet.randomCheer() }) {
                Image(systemName: "quote.bubble.fill")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.35))
            }
            .buttonStyle(.plain)
            .disabled(pet.isPlaying)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(pet.moodColor.opacity(0.25), lineWidth: 1)
                )
        )
    }

    private var statsRow: some View {
        VStack(spacing: 5) {
            StatBar(title: "Hunger", value: pet.hunger, tint: Color(red: 1, green: 0.55, blue: 0.35))
            StatBar(title: "Joy", value: pet.happiness, tint: Color(red: 0.45, green: 0.85, blue: 0.55))
            StatBar(title: "Sleep", value: pet.sleepiness, tint: Color(red: 0.55, green: 0.72, blue: 0.95))
        }
    }

    private var actionRow: some View {
        HStack(spacing: 7) {
            IslandButton(title: "Feed", symbol: "carrot.fill", tint: Color(red: 1, green: 0.55, blue: 0.35)) {
                pet.feed()
            }
            IslandButton(title: "Pet", symbol: "hand.tap.fill", tint: Color(red: 0.95, green: 0.7, blue: 0.85)) {
                pet.pet()
            }
            IslandButton(title: pet.mood == .sleeping || pet.mood == .drowsy ? "Wake" : "Nap", symbol: "moon.zzz.fill", tint: Color(red: 0.55, green: 0.72, blue: 0.95)) {
                pet.wakeOrSleep()
            }
            IslandButton(title: "Play", symbol: "gamecontroller.fill", tint: Color(red: 0.45, green: 0.85, blue: 0.55)) {
                pet.startSnackGame()
            }
        }
    }

    private var gameHUD: some View {
        HStack {
            Label("\(pet.score)", systemImage: "star.fill")
                .foregroundColor(Color(red: 0.95, green: 0.75, blue: 0.35))
            Spacer()
            Text("\(pet.gameSecondsLeft)s")
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Text("Best \(pet.highScore)")
                .foregroundColor(.white.opacity(0.4))
        }
        .font(.system(size: 12, weight: .bold, design: .rounded))
        .padding(.vertical, 6)
    }

    private var snackArena: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.1, green: 0.22, blue: 0.2),
                                Color(red: 0.05, green: 0.08, blue: 0.1),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    )

                ForEach(pet.snacks) { snack in
                    Text(snack.emoji)
                        .font(.system(size: 22))
                        .position(
                            x: snack.x * geo.size.width,
                            y: snack.y * geo.size.height
                        )
                        .onTapGesture {
                            pet.catchSnack(snack.id)
                        }
                        .transition(.scale)
                }

                Text("tap falling snacks")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.25))
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 8)
            }
        }
        .frame(height: 88)
    }

    private var footerHint: some View {
        HStack {
            Text("Fed \(pet.totalFed) · Best game \(pet.highScore)")
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.3))
            Spacer()
            Text("hover island · demo for builders")
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.22))
        }
        .padding(.top, 2)
    }
}

// MARK: - Bits

struct StatBar: View {
    let title: String
    let value: Double
    let tint: Color

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.4))
                .frame(width: 42, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.06))
                    Capsule()
                        .fill(
                            LinearGradient(colors: [tint.opacity(0.85), tint], startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(width: max(6, geo.size.width * CGFloat(min(100, value) / 100)))
                        .shadow(color: tint.opacity(0.45), radius: 3)
                }
            }
            .frame(height: 7)
        }
    }
}

struct IslandButton: View {
    let title: String
    let symbol: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .semibold))
                Text(title)
                    .font(.system(size: 9, weight: .bold, design: .rounded))
            }
            .foregroundColor(tint)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(tint.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(tint.opacity(0.28), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
