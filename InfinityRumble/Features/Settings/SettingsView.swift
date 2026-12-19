import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    header
                    glassSection
                    gameplaySection
                    audioSection
                    appearanceSection
                    languageSection
                }
                .padding(20)
            }
        }
        .navigationTitle(appState.language == "de" ? "Einstellungen" : "Settings")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: appState.glassStyle) { _, _ in appState.save() }
        .onChange(of: appState.theme) { _, _ in appState.save() }
        .onChange(of: appState.autoShoot) { _, _ in appState.save() }
        .onChange(of: appState.autoFocus) { _, _ in appState.save() }
        .onChange(of: appState.joystickSize) { _, _ in appState.save() }
        .onChange(of: appState.language) { _, _ in appState.save() }
        .onChange(of: appState.glassInteractive) { _, _ in appState.save() }
        .onChange(of: appState.glassTintEnabled) { _, _ in appState.save() }
    }

    private var header: some View {
        Text(appState.language == "de"
             ? "Liquid Glass wird über System-Varianten gesteuert. Einen freien Transparenz-Slider gibt es bei Apple nicht."
             : "Liquid Glass is controlled via system variants. Apple does not expose a free transparency slider.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.bottom, 4)
    }

    private var glassSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Label("Liquid Glass", systemImage: "rectangle.on.rectangle.angled")
                    .font(.headline)

                Picker(appState.language == "de" ? "Stil" : "Style", selection: $appState.glassStyle) {
                    ForEach(LiquidGlassStyle.allCases) { s in
                        Text(s.label).tag(s)
                    }
                }
                .pickerStyle(.segmented)

                Toggle(appState.language == "de" ? "Interaktiv (Bounce/Shimmer)" : "Interactive (bounce/shimmer)",
                       isOn: $appState.glassInteractive)
                    .tint(.green)

                Toggle(appState.language == "de" ? "Accent-Tint" : "Accent tint",
                       isOn: $appState.glassTintEnabled)
                    .tint(.green)

                // Preview
                HStack {
                    Text("Preview")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                }
                .padding()
                .irGlass(cornerRadius: 16)
            }
        }
    }

    private var gameplaySection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Label(appState.language == "de" ? "Gameplay" : "Gameplay", systemImage: "gamecontroller")
                    .font(.headline)
                Toggle("Auto-Focus", isOn: $appState.autoFocus).tint(.green)
                Toggle("Auto-Shoot", isOn: $appState.autoShoot).tint(.green)
                Toggle(appState.language == "de" ? "Schuss-Tracer" : "Shot tracers", isOn: $appState.tracers).tint(.green)
                Toggle(appState.language == "de" ? "Partikel" : "Particles", isOn: $appState.particles).tint(.green)

                VStack(alignment: .leading) {
                    Text(appState.language == "de" ? "Joystick-Größe" : "Joystick size")
                        .font(.subheadline)
                    Slider(value: $appState.joystickSize, in: 0.7...1.4, step: 0.05)
                        .tint(.cyan)
                }

                Picker(appState.language == "de" ? "Kamera" : "Camera", selection: $appState.cameraMode) {
                    Text(appState.language == "de" ? "Nah (Kugel sichtbar)" : "Near (ball visible)").tag(0)
                    Text(appState.language == "de" ? "Weit (Übersicht)" : "Far (overview)").tag(1)
                }
            }
        }
    }

    private var audioSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("Audio", systemImage: "speaker.wave.2.fill").font(.headline)
                Toggle(appState.language == "de" ? "Soundeffekte" : "Sound effects", isOn: $appState.soundEffects).tint(.green)
                Toggle(appState.language == "de" ? "Hintergrundmusik" : "Background music", isOn: $appState.backgroundMusic).tint(.green)
            }
        }
    }

    private var appearanceSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Label(appState.language == "de" ? "Erscheinungsbild" : "Appearance", systemImage: "circle.lefthalf.filled")
                    .font(.headline)
                Picker("", selection: $appState.theme) {
                    ForEach(AppTheme.allCases) { t in
                        Text(t.label).tag(t)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var languageSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Label(appState.language == "de" ? "Sprache" : "Language", systemImage: "globe")
                    .font(.headline)
                Picker("", selection: $appState.language) {
                    Text("Deutsch").tag("de")
                    Text("English").tag("en")
                }
                .pickerStyle(.segmented)
            }
        }
    }
}
