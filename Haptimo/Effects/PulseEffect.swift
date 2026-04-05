import SwiftUI

struct PulseEffect: View {
    let item: VisualEffectItem
    let mode: InteractionMode

    @State private var animating = false

    var body: some View {
        let color = Color.effectColor(for: mode)

        ZStack {
            // Outer pulse ring
            Circle()
                .stroke(color.opacity(animating ? 0.0 : 0.4), lineWidth: animating ? 1.5 : 3)
                .frame(width: animating ? 100 : 30, height: animating ? 100 : 30)

            // Inner glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [color.opacity(animating ? 0.0 : 0.35), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: animating ? 50 : 15
                    )
                )
                .frame(width: animating ? 100 : 30, height: animating ? 100 : 30)
        }
        .position(item.position)
        .onAppear {
            withAnimation(.easeInOut(duration: item.lifetime)) {
                animating = true
            }
        }
    }
}
