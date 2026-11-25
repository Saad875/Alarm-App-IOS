import SwiftUI

extension View {
    /// Shows an alert whenever `message` is not nil.
    func errorAlert(_ message: Binding<String?>) -> some View {
        alert("Something went wrong",
              isPresented: Binding(get: { message.wrappedValue != nil },
                                   set: { if !$0 { message.wrappedValue = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message.wrappedValue ?? "")
        }
    }
}
