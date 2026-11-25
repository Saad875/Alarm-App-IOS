import SwiftUI

/// Round button like the ones in the iOS Clock app.
struct CircleButtonStyle: ButtonStyle {
    var color: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(color)
            .frame(width: 84, height: 84)
            .background(Circle().fill(color.opacity(configuration.isPressed ? 0.35 : 0.2)))
    }
}
