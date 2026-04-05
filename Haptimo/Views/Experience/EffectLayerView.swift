import SwiftUI

struct EffectLayerView: View {
    let effects: [VisualEffectItem]
    let mode: InteractionMode

    var body: some View {
        ZStack {
            ForEach(effects) { item in
                effectView(for: item)
            }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func effectView(for item: VisualEffectItem) -> some View {
        switch item.type {
        case .ripple, .trail:
            RippleEffect(item: item, mode: mode)
        case .bubble:
            BubbleEffect(item: item, mode: mode)
        case .pulse:
            PulseEffect(item: item, mode: mode)
        }
    }
}
