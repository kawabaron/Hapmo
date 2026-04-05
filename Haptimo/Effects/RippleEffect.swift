import SwiftUI

struct RippleEffect: View {
    let item: VisualEffectItem
    let mode: InteractionMode

    @State private var animating = false

    var body: some View {
        let color = Color.effectColor(for: mode)

        ZStack {
            // Outer ring
            Circle()
                .stroke(color.opacity(animating ? 0.0 : 0.5), lineWidth: animating ? 1 : 2)
                .frame(width: animating ? 120 : 20, height: animating ? 120 : 20)

            // Inner ring
            Circle()
                .stroke(color.opacity(animating ? 0.0 : 0.3), lineWidth: animating ? 0.5 : 1.5)
                .frame(width: animating ? 80 : 10, height: animating ? 80 : 10)

            // Center dot
            Circle()
                .fill(color.opacity(animating ? 0.0 : 0.6))
                .frame(width: 6, height: 6)
        }
        .position(item.position)
        .onAppear {
            withAnimation(.easeOut(duration: item.lifetime)) {
                animating = true
            }
        }
    }
}
