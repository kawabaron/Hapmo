import SwiftUI

struct ToggleRowView: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(Color.white.opacity(0.5))
                .labelsHidden()
        }
        .padding(.vertical, 4)
    }
}
