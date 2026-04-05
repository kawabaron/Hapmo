import SwiftUI

struct ExperienceCanvasView: View {
    @ObservedObject var viewModel: ExperienceViewModel

    @State private var touchPosition: CGPoint? = nil
    @State private var longPressLocation: CGPoint? = nil
    @State private var isLongPressing = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Touch area
                Color.clear
                    .contentShape(Rectangle())

                // Touch indicator
                TouchOverlayView(position: touchPosition, mode: viewModel.mode)

                // Effects
                EffectLayerView(effects: viewModel.effects, mode: viewModel.mode)
            }
            .gesture(dragGesture(in: geometry))
            .simultaneousGesture(tapGesture(in: geometry))
            .simultaneousGesture(longPressGesture(in: geometry))
        }
    }

    // MARK: - Gestures

    private func tapGesture(in geometry: GeometryProxy) -> some Gesture {
        SpatialTapGesture()
            .onEnded { value in
                let loc = value.location
                viewModel.onTap(at: loc)
                showTouchFeedback(at: loc)
            }
    }

    private func longPressGesture(in geometry: GeometryProxy) -> some Gesture {
        LongPressGesture(minimumDuration: AppConstants.Timing.longPressMinDuration)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .onChanged { value in
                switch value {
                case .first(true):
                    break
                case .second(true, let drag):
                    if let drag = drag {
                        let loc = drag.location
                        if !isLongPressing {
                            isLongPressing = true
                            longPressLocation = loc
                            viewModel.onLongPressBegan(at: loc)
                        } else {
                            viewModel.onLongPressChanged(at: loc)
                        }
                        touchPosition = loc
                    }
                default:
                    break
                }
            }
            .onEnded { _ in
                if isLongPressing {
                    isLongPressing = false
                    longPressLocation = nil
                    viewModel.onLongPressEnded()
                    touchPosition = nil
                }
            }
    }

    private func dragGesture(in geometry: GeometryProxy) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { value in
                guard !isLongPressing else { return }
                let loc = value.location
                let velocity = CGSize(
                    width: value.predictedEndLocation.x - loc.x,
                    height: value.predictedEndLocation.y - loc.y
                )
                viewModel.onDragChanged(at: loc, velocity: velocity)
                touchPosition = loc
            }
            .onEnded { _ in
                guard !isLongPressing else { return }
                viewModel.onDragEnded()
                touchPosition = nil
            }
    }

    private func showTouchFeedback(at location: CGPoint) {
        touchPosition = location
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if touchPosition == location {
                touchPosition = nil
            }
        }
    }
}
