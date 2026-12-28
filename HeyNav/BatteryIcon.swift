import SwiftUI

/// The battery as macOS draws it: filled to the actual level, with a bolt over it while
/// charging. SF Symbols only has a bolt variant of the full battery, which would show a
/// laptop plugged in at 20% as full.
struct BatteryIcon: View {
    let level: Int
    let isCharging: Bool

    private static let bodySize = CGSize(width: 23, height: 12)

    static func fillFraction(forLevel level: Int) -> CGFloat {
        CGFloat(min(max(level, 0), 100)) / 100
    }

    var body: some View {
        Canvas { context, size in
            let shell = CGRect(
                origin: CGPoint(x: 0.5, y: (size.height - Self.bodySize.height) / 2),
                size: Self.bodySize
            )
            let ink = GraphicsContext.Shading.foreground

            var faded = context
            faded.opacity = 0.45
            faded.stroke(Path(roundedRect: shell.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 3.5), with: ink, lineWidth: 1)
            faded.fill(
                Path(roundedRect: CGRect(x: shell.maxX + 1, y: shell.midY - 2, width: 1.5, height: 4), cornerRadius: 0.75),
                with: ink
            )

            // Clipping a full-width shape keeps the corners right at low levels.
            let inside = shell.insetBy(dx: 2, dy: 2)
            var charge = context
            charge.clip(to: Path(CGRect(
                x: inside.minX, y: inside.minY,
                width: inside.width * Self.fillFraction(forLevel: self.level), height: inside.height
            )))
            charge.fill(Path(roundedRect: inside, cornerRadius: 2), with: ink)

            if isCharging {
                let bolt = Self.bolt(in: CGRect(x: shell.midX - 4.5, y: size.height / 2 - 7.5, width: 9, height: 15))
                var eraser = context
                eraser.blendMode = .destinationOut
                eraser.stroke(bolt, with: .color(.black), style: StrokeStyle(lineWidth: 3, lineJoin: .round))
                context.fill(bolt, with: ink)
            }
        }
        .frame(width: 27, height: 16)
        .accessibilityElement()
        .accessibilityLabel("Battery \(level) percent\(isCharging ? ", charging" : "")")
    }

    private static func bolt(in rect: CGRect) -> Path {
        let points: [(CGFloat, CGFloat)] = [(0.62, 0), (0, 0.57), (0.44, 0.57), (0.38, 1), (1, 0.43), (0.56, 0.43)]
        return Path { path in
            path.addLines(points.map { CGPoint(x: rect.minX + $0.0 * rect.width, y: rect.minY + $0.1 * rect.height) })
            path.closeSubpath()
        }
    }
}
