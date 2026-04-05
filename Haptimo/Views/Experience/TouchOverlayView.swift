import SwiftUI

struct TouchOverlayView: View {
    let position: CGPoint?
    let mode: InteractionMode

    var body: some View {
        ZStack {
            if let pos = position {
                Circle()
                    .fill(Color.effectColor(for: mode).opacity(0.08))
                    .frame(width: 60, height: 60)
                    .position(pos)
                    .animation(.easeOut(duration: 0.15), value: pos.x)
                    .animation(.easeOut(duration: 0.15), value: pos.y)
            }
        }
        .allowsHitTesting(false)
    }
}
