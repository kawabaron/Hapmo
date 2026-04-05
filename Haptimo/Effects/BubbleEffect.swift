import SwiftUI

struct BubbleEffect: View {
    let item: VisualEffectItem
    let mode: InteractionMode

    @State private var animating = false

    private var bubbleCount: Int {
        if case .bubbleCount(let count) = item.extra {
            return count
        }
        return 3
    }

    var body: some View {
        let color = Color.effectColor(for: mode)

        ZStack {
            ForEach(0..<bubbleCount, id: \.self) { index in
                let offset = bubbleOffset(for: index)
                let size = CGFloat.random(in: 8...18)

                Circle()
                    .fill(color.opacity(animating ? 0.0 : 0.5))
                    .frame(width: animating ? size * 1.8 : size * 0.3, height: animating ? size * 1.8 : size * 0.3)
                    .overlay(
                        Circle()
                            .stroke(color.opacity(animating ? 0.0 : 0.3), lineWidth: 1)
                    )
                    .offset(x: offset.x, y: offset.y + (animating ? -20 : 0))
            }
        }
        .position(item.position)
        .onAppear {
            withAnimation(.easeOut(duration: item.lifetime)) {
                animating = true
            }
        }
    }

    private func bubbleOffset(for index: Int) -> CGPoint {
        let angle = Double(index) * (2 * .pi / Double(bubbleCount)) + Double.random(in: -0.3...0.3)
        let radius = CGFloat.random(in: 5...20)
        return CGPoint(x: cos(angle) * radius, y: sin(angle) * radius)
    }
}
