import AppKit
import SwiftUI

/// Classic Snorlax-look fan sprite (cream face+belly, pointed ears, fangs).
/// Prefers bundled AI PNGs when present; falls back to hand-drawn Canvas art.
struct SnorlaxView: View {
    let mood: PetMood
    let snorePhase: Double
    let bellyScale: CGFloat
    var compact: Bool = false

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let breathe = 1 + 0.02 * sin(t * (mood == .sleeping ? 1.15 : 2.1))
            let bob = mood == .sleeping ? sin(t * 1.3) * 1.2 : sin(t * 2.4) * 2.0

            ZStack {
                Ellipse()
                    .fill(Color.black.opacity(0.35))
                    .frame(width: compact ? 48 : 86, height: compact ? 9 : 13)
                    .offset(y: compact ? 30 : 50)
                    .blur(radius: 2)

                Group {
                    if let image = spriteImage {
                        Image(nsImage: image)
                            .resizable()
                            .interpolation(.high)
                            .aspectRatio(contentMode: .fit)
                    } else {
                        DrawnSnorlax(mood: mood, t: t)
                    }
                }
                .scaleEffect(x: bellyScale * breathe, y: bellyScale * breathe, anchor: .bottom)
                .offset(y: bob)
                .frame(width: compact ? 64 : 128, height: compact ? 64 : 128)

                if mood == .sleeping || mood == .drowsy {
                    snoreBubbles(t: t)
                        .offset(x: compact ? 26 : 48, y: compact ? -26 : -44)
                }
            }
            .frame(width: compact ? 72 : 140, height: compact ? 72 : 130)
        }
    }

    private var spriteImage: NSImage? {
        let name: String
        switch mood {
        case .hungry:
            name = "snorlax-hungry"
        case .happy, .playing, .stuffed:
            name = "snorlax-happy"
        default:
            name = "snorlax-sleep"
        }
        if let url = Bundle.module.url(forResource: name, withExtension: "png"),
           let img = NSImage(contentsOf: url) {
            return img
        }
        // Dev fallback when running without bundled resources
        let path = "Resources/\(name).png"
        if let img = NSImage(contentsOfFile: path) { return img }
        return nil
    }

    private func snoreBubbles(t: TimeInterval) -> some View {
        let phase = (sin(t * 1.8) + 1) / 2
        return ZStack {
            Text("z")
                .font(.system(size: compact ? 8 : 11, weight: .black, design: .rounded))
                .foregroundColor(.white.opacity(0.35 + phase * 0.45))
                .offset(x: -4, y: 6 - phase * 8)
            Text("Z")
                .font(.system(size: compact ? 10 : 14, weight: .black, design: .rounded))
                .foregroundColor(.white.opacity(0.25 + phase * 0.5))
                .offset(x: 6, y: -2 - phase * 12)
            Text("Z")
                .font(.system(size: compact ? 12 : 18, weight: .black, design: .rounded))
                .foregroundColor(Color(red: 0.55, green: 0.78, blue: 0.95).opacity(0.35 + phase * 0.45))
                .offset(x: 14, y: -12 - phase * 14)
        }
    }
}

/// Hand-drawn classic silhouette so it still reads as Snorlax without assets.
struct DrawnSnorlax: View {
    let mood: PetMood
    let t: TimeInterval

    private let bodyTeal = Color(red: 0.22, green: 0.45, blue: 0.52)
    private let bodyDark = Color(red: 0.14, green: 0.32, blue: 0.38)
    private let cream = Color(red: 0.93, green: 0.86, blue: 0.68)
    private let creamDeep = Color(red: 0.82, green: 0.72, blue: 0.52)
    private let footPad = Color(red: 0.72, green: 0.48, blue: 0.32)

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let cx = w * 0.5

            // Feet
            drawFoot(context, CGRect(x: w * 0.22, y: h * 0.78, width: w * 0.22, height: h * 0.16))
            drawFoot(context, CGRect(x: w * 0.56, y: h * 0.78, width: w * 0.22, height: h * 0.16))

            // Body (teal)
            var body = Path(ellipseIn: CGRect(x: w * 0.12, y: h * 0.28, width: w * 0.76, height: h * 0.58))
            context.fill(body, with: .color(bodyTeal))

            // Arms
            var leftArm = Path(ellipseIn: CGRect(x: w * 0.05, y: h * 0.48, width: w * 0.2, height: h * 0.22))
            var rightArm = Path(ellipseIn: CGRect(x: w * 0.75, y: h * 0.48, width: w * 0.2, height: h * 0.22))
            context.fill(leftArm, with: .color(bodyTeal))
            context.fill(rightArm, with: .color(bodyTeal))

            // Head (teal crown)
            var head = Path(ellipseIn: CGRect(x: w * 0.22, y: h * 0.08, width: w * 0.56, height: h * 0.42))
            context.fill(head, with: .color(bodyTeal))

            // Ears (pointed)
            drawEar(context, tip: CGPoint(x: w * 0.27, y: h * 0.04), baseL: CGPoint(x: w * 0.22, y: h * 0.18), baseR: CGPoint(x: w * 0.34, y: h * 0.16))
            drawEar(context, tip: CGPoint(x: w * 0.73, y: h * 0.04), baseL: CGPoint(x: w * 0.66, y: h * 0.16), baseR: CGPoint(x: w * 0.78, y: h * 0.18))

            // Cream face + belly (connected classic look)
            var creamPatch = Path()
            creamPatch.move(to: CGPoint(x: cx, y: h * 0.14))
            creamPatch.addCurve(
                to: CGPoint(x: w * 0.78, y: h * 0.36),
                control1: CGPoint(x: w * 0.72, y: h * 0.12),
                control2: CGPoint(x: w * 0.84, y: h * 0.24)
            )
            creamPatch.addCurve(
                to: CGPoint(x: w * 0.72, y: h * 0.78),
                control1: CGPoint(x: w * 0.86, y: h * 0.52),
                control2: CGPoint(x: w * 0.80, y: h * 0.70)
            )
            creamPatch.addCurve(
                to: CGPoint(x: w * 0.28, y: h * 0.78),
                control1: CGPoint(x: w * 0.62, y: h * 0.86),
                control2: CGPoint(x: w * 0.38, y: h * 0.86)
            )
            creamPatch.addCurve(
                to: CGPoint(x: w * 0.22, y: h * 0.36),
                control1: CGPoint(x: w * 0.20, y: h * 0.70),
                control2: CGPoint(x: w * 0.14, y: h * 0.52)
            )
            creamPatch.addCurve(
                to: CGPoint(x: cx, y: h * 0.14),
                control1: CGPoint(x: w * 0.16, y: h * 0.24),
                control2: CGPoint(x: w * 0.28, y: h * 0.12)
            )
            context.fill(creamPatch, with: .color(cream))

            // Soft belly shading
            var bellyShade = Path(ellipseIn: CGRect(x: w * 0.34, y: h * 0.48, width: w * 0.32, height: h * 0.22))
            context.fill(bellyShade, with: .color(creamDeep.opacity(0.28)))

            // Face
            drawFace(context, size: size)

            // Outline hint
            context.stroke(body, with: .color(bodyDark.opacity(0.35)), lineWidth: w * 0.012)
        }
    }

    private func drawEar(_ context: GraphicsContext, tip: CGPoint, baseL: CGPoint, baseR: CGPoint) {
        var ear = Path()
        ear.move(to: tip)
        ear.addLine(to: baseL)
        ear.addLine(to: baseR)
        ear.closeSubpath()
        context.fill(ear, with: .color(bodyTeal))
        // inner cream
        let mid = CGPoint(x: (baseL.x + baseR.x) / 2, y: (baseL.y + tip.y) / 2 + 2)
        var inner = Path()
        inner.move(to: CGPoint(x: tip.x, y: tip.y + 4))
        inner.addLine(to: CGPoint(x: (baseL.x + tip.x) / 2, y: (baseL.y + tip.y) / 2 + 2))
        inner.addLine(to: CGPoint(x: (baseR.x + tip.x) / 2, y: (baseR.y + tip.y) / 2 + 2))
        inner.closeSubpath()
        context.fill(inner, with: .color(cream.opacity(0.85)))
        _ = mid
    }

    private func drawFoot(_ context: GraphicsContext, _ rect: CGRect) {
        var foot = Path(ellipseIn: rect)
        context.fill(foot, with: .color(bodyTeal))
        let pad = CGRect(
            x: rect.midX - rect.width * 0.28,
            y: rect.midY - rect.height * 0.1,
            width: rect.width * 0.56,
            height: rect.height * 0.45
        )
        context.fill(Path(ellipseIn: pad), with: .color(footPad))
    }

    private func drawFace(_ context: GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height
        let eyeY = h * 0.34
        let eyeClosed = mood == .sleeping || mood == .drowsy || mood == .stuffed

        if eyeClosed {
            for x in [w * 0.38, w * 0.62] {
                var lid = Path()
                lid.move(to: CGPoint(x: x - w * 0.045, y: eyeY))
                lid.addQuadCurve(
                    to: CGPoint(x: x + w * 0.045, y: eyeY),
                    control: CGPoint(x: x, y: eyeY + h * 0.02)
                )
                context.stroke(lid, with: .color(.black.opacity(0.75)), lineWidth: w * 0.014)
            }
        } else {
            for x in [w * 0.38, w * 0.62] {
                let eye = CGRect(x: x - w * 0.035, y: eyeY - h * 0.03, width: w * 0.07, height: h * 0.07)
                context.fill(Path(ellipseIn: eye), with: .color(.white))
                let pupil = CGRect(x: x - w * 0.018, y: eyeY - h * 0.012, width: w * 0.036, height: h * 0.036)
                context.fill(Path(ellipseIn: pupil), with: .color(.black.opacity(0.85)))
            }
        }

        // Mouth + upward fangs
        let mouthY = h * 0.44
        var mouth = Path()
        mouth.move(to: CGPoint(x: w * 0.42, y: mouthY))
        mouth.addQuadCurve(
            to: CGPoint(x: w * 0.58, y: mouthY),
            control: CGPoint(x: w * 0.5, y: mouthY + (mood == .hungry ? h * 0.04 : h * 0.02))
        )
        context.stroke(mouth, with: .color(.black.opacity(0.7)), lineWidth: w * 0.012)

        // Fangs (up from lower jaw)
        for x in [w * 0.46, w * 0.54] {
            var fang = Path()
            fang.move(to: CGPoint(x: x - w * 0.012, y: mouthY + h * 0.01))
            fang.addLine(to: CGPoint(x: x, y: mouthY - h * 0.025))
            fang.addLine(to: CGPoint(x: x + w * 0.012, y: mouthY + h * 0.01))
            fang.closeSubpath()
            context.fill(fang, with: .color(.white))
            context.stroke(fang, with: .color(.black.opacity(0.35)), lineWidth: 0.5)
        }

        if mood == .hungry {
            // little sweat drop
            var drop = Path(ellipseIn: CGRect(x: w * 0.72, y: h * 0.28, width: w * 0.05, height: h * 0.08))
            context.fill(drop, with: .color(Color(red: 0.55, green: 0.8, blue: 0.95).opacity(0.85)))
        }
    }
}
