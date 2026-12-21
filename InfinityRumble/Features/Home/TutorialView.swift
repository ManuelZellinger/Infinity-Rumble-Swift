import SwiftUI

struct TutorialView: View {
    @EnvironmentObject private var appState: AppState
    @AppStorage("tutorialDone") private var tutorialDone = false
    var onFinished: () -> Void

    @State private var page = 0
    private var de: Bool { appState.language == "de" }

    private var pages: [(String, String)] {
        de ? [
            ("Willkommen", "Infinity Rumble — Neon-Arena. Du rollst nur in die Blickrichtung."),
            ("Steuerung", "Joystick = drehen/fahren. Taste = Boxen oder Schießen."),
            ("Modi", "Box: schubsen & fallen. Schießen: Treffer. Farbe: einfärben in 2 Min."),
            ("Autofokus", "Optional in den Einstellungen: leicht ausrichten und abbremsen."),
            ("Fertig", "Überspringen geht. Viel Erfolg!")
        ] : [
            ("Welcome", "Infinity Rumble — neon arena. You only roll facing forward."),
            ("Controls", "Joystick = turn/drive. Button = box or shoot."),
            ("Modes", "Box: push & fall. Shoot: hits. Paint: 2 min color fight."),
            ("Autofocus", "Optional in Settings: slight aim assist and brake."),
            ("Done", "You can always skip. Have fun!")
        ]
    }

    var body: some View {
        VStack(spacing: 20) {
            Text(pages[page].0)
                .font(.title2.weight(.bold))
            Text(pages[page].1)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            HStack {
                Button(de ? "Überspringen" : "Skip") {
                    tutorialDone = true
                    onFinished()
                }
                Spacer()
                if page < pages.count - 1 {
                    Button(de ? "Weiter" : "Next") { page += 1 }
                        .buttonStyle(.borderedProminent)
                } else {
                    Button(de ? "Los" : "Go") {
                        tutorialDone = true
                        onFinished()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(24)
        .irGlass(20)
        .padding()
    }
}
