import Foundation

final class Throttle {
    private let interval: TimeInterval
    private var lastFireTime: Date = .distantPast
    private let queue: DispatchQueue

    init(interval: TimeInterval, queue: DispatchQueue = .main) {
        self.interval = interval
        self.queue = queue
    }

    func execute(_ action: @escaping () -> Void) {
        let now = Date()
        guard now.timeIntervalSince(lastFireTime) >= interval else { return }
        lastFireTime = now
        queue.async { action() }
    }
}
