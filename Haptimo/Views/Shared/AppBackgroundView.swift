import SwiftUI

struct AppBackgroundView: View {
    let theme: ThemeStyle

    var body: some View {
        LinearGradient(
            colors: theme.backgroundGradient,
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
