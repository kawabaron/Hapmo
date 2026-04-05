import CoreGraphics

extension CGFloat {
    func clamped(to range: ClosedRange<CGFloat>) -> CGFloat {
        min(max(self, range.lowerBound), range.upperBound)
    }

    func mapped(from source: ClosedRange<CGFloat>, to target: ClosedRange<CGFloat>) -> CGFloat {
        let normalized = (self - source.lowerBound) / (source.upperBound - source.lowerBound)
        return target.lowerBound + normalized * (target.upperBound - target.lowerBound)
    }
}
