import SwiftUI

@main
struct Lumix_iOSApp: App {
    @StateObject private var lumix_app = Lumix.App()

    var body: some Scene {
        WindowGroup {
            iOS_LumixTerminal()
                .environmentObject(lumix_app)
        }
    }
}

struct iOS_LumixTerminal: View {
    @EnvironmentObject private var lumix_app: Lumix.App

    var body: some View {
        ZStack {
            // Make sure that our background color extends to all parts of the screen
            Color(lumix_app.config.backgroundColor).ignoresSafeArea()

            Lumix.Terminal()
        }
    }
}

struct iOS_LumixInitView: View {
    @EnvironmentObject private var lumix_app: Lumix.App

    var body: some View {
        VStack {
            Image("AppIconImage")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 96)
            Text("Lumix")
            Text("State: \(lumix_app.readiness.rawValue)")
        }
        .padding()
    }
}
