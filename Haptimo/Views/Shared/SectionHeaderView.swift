import SwiftUI

struct SectionHeaderView: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(.system(size: 12, weight: .semibold, design: .default))
            .foregroundStyle(.white.opacity(0.4))
            .tracking(1.2)
    }
}
