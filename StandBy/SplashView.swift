import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var appState: AppState
    @State private var opacity = 0.0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("StandBy")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(.white)
                .opacity(opacity)
        }
        .onAppear {
            if appState.allRequiredGranted {
                appState.route = .standby
                return
            }
            withAnimation(.easeIn(duration: 0.8)) {
                opacity = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                appState.goToOnboarding()
            }
        }
    }
}
