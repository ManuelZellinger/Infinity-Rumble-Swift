import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            Color.black.opacity(0.93).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 14) {
                    Text(appState.t(
                        "Liquid Glass: Apple-API (Regular / Clear / Aus). Kein freier Transparenz-Slider.",
                        "Liquid Glass: Apple API (Regular / Clear / Off). No free transparency slider."
                    ))
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                    glassSection
                    gameplaySection
                    audioSection
                    appearanceSection
                    languageSection
                    serverSection
                }
                .padding(18)
            }
        }
        .navigationTitle(appState.t("Einstellungen", "Settings"))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { appState.save() }
    }

    private var glassSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("Liquid Glass", systemImage: "rectangle.on.rectangle.angled").font(.headline)
                Picker("", selection: $appState.glassStyle) {
                    ForEach(LiquidGlassStyle.allCases) { s in
                        Text(s.label(appState.language == "de")).tag(s)
                    }
                }
                .pickerStyle(.segmented)
                Toggle(appState.t("Interaktiv", "Interactive"), isOn: $appState.glassInteractive).tint(.green)
                Toggle("Accent Tint", isOn: $appState.glassTintEnabled).tint(.green)
                Text("Preview").font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding().irGlass(14)
            }
        }
    }

    private var gameplaySection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Gameplay", systemImage: "gamecontroller").font(.headline)
                Toggle("Auto-Focus", isOn: $appState.autoFocus).tint(.green)
                Toggle("Auto-Shoot", isOn: $appState.autoShoot).tint(.green)
                Toggle(appState.t("Schuss-Tracer", "Shot tracers"), isOn: $appState.tracers).tint(.green)
                Toggle(appState.t("Partikel", "Particles"), isOn: $appState.particles).tint(.green)
                Text(appState.t("Joystick-Größe", "Joystick size")).font(.subheadline)
                Slider(value: $appState.joystickSize, in: 0.7...1.4, step: 0.05).tint(.cyan)
                Picker(appState.t("Kamera", "Camera"), selection: $appState.cameraMode) {
                    Text(appState.t("Nah", "Near")).tag(0)
                    Text(appState.t("Weit", "Far")).tag(1)
                }
            }
        }
    }

    private var audioSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Audio", systemImage: "speaker.wave.2.fill").font(.headline)
                Toggle(appState.t("Soundeffekte", "Sound effects"), isOn: $appState.soundEffects).tint(.green)
                Toggle(appState.t("Musik", "Music"), isOn: $appState.backgroundMusic).tint(.green)
            }
        }
    }

    private var appearanceSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label(appState.t("Erscheinungsbild", "Appearance"), systemImage: "circle.lefthalf.filled").font(.headline)
                Picker("", selection: $appState.theme) {
                    ForEach(AppTheme.allCases) { t in
                        Text(t.label(appState.language == "de")).tag(t)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var languageSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label(appState.t("Sprache", "Language"), systemImage: "globe").font(.headline)
                Picker("", selection: $appState.language) {
                    Text("Deutsch").tag("de")
                    Text("English").tag("en")
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var serverSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Label("WebSocket", systemImage: "network").font(.headline)
                TextField("wss://…", text: $appState.serverURL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(.footnote)
            }
        }
    }
}
