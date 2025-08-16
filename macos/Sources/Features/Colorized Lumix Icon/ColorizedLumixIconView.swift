import SwiftUI
import Cocoa

// For testing.
struct ColorizedLumixIconView: View {
    var body: some View {
        Image(nsImage: ColorizedLumixIcon(
            screenColors: [.purple, .blue],
            ghostColor: .yellow,
            frame: .aluminum
        ).makeImage()!)
    }
}
