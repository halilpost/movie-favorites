import SwiftUI

extension View {
    @ViewBuilder
    func applyLocale(_ locale: Locale?) -> some View {
        if let locale {
            environment(\.locale, locale)
        } else {
            self
        }
    }
}
