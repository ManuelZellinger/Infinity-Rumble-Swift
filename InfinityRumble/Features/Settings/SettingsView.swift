import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    private var de: Bool { appState.language == "de" }

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 14) {
                    glassSection
                    gameplaySection
                    audioSection
                    appearanceSection
                    languageSection
                    serverSection
                }
                .padding(16)
                .irAdaptiveWidth()
            }
        }
        .navigationTitle(de ? "Einstellungen" : "Settings")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { appState.persistSettings() }
    }

    private var glassSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("Liquid Glass", systemImage: "rectangle.on.rectangle.angled")
                    .font(.headline)
                Text(de
                      ? "iOS nutzt Apple glassEffect (Regular / Clear / Interactive). Android & Windows: visueller Klon."
                      : "iOS uses Apple glassEffect. Android & Windows: visual clone.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("", selection: $appState.glassVariant) {
                    ForEach(IRGlassPreset.allCases) { p in
                        Text(p.label(de)).tag(p.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                Toggle(de ? "Bewegung reduzieren" : "Reduce motion", isOn: $appState.reduceMotion)
                    .tint(.green)
            }
        }
    }

    private var gameplaySection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label(de ? "Gameplay" : "Gameplay", systemImage: "gamecontroller")
                    .font(.headline)
                Toggle("Auto-Focus", isOn: $appState.autoFocus).tint(.green)
                Toggle("Auto-Shoot", isOn: $appState.autoShoot).tint(.green)
                Toggle(de ? "Schuss-Tracer" : "Shot tracers", isOn: $appState.tracers).tint(.green)
                Toggle(de ? "Partikel" : "Particles", isOn: $appState.particles).tint(.green)
                Text(de ? "Joystick-Größe" : "Joystick size").font(.subheadline)
                Slider(value: $appState.joystickSize, in: 0.7...1.4, step: 0.05).tint(.cyan)
                Picker(de ? "Kamera" : "Camera", selection: $appState.cameraMode) {
                    Text(de ? "Nah" : "Near").tag(0)
                    Text(de ? "Weit" : "Far").tag(1)
                }
            }
        }
    }

    private var audioSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Audio", systemImage: "speaker.wave.2.fill").font(.headline)
                Toggle(de ? "Soundeffekte" : "Sound effects", isOn: $appState.soundEffects).tint(.green)
                Toggle(de ? "Musik" : "Music", isOn: $appState.backgroundMusic).tint(.green)
            }
        }
    }

    private var appearanceSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label(de ? "Erscheinungsbild" : "Appearance", systemImage: "circle.lefthalf.filled")
                    .font(.headline)
                Picker("", selection: $appState.theme) {
                    ForEach(AppTheme.allCases) { t in
                        Text(t.label(de)).tag(t)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var languageSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label(de ? "Sprache" : "Language", systemImage: "globe").font(.headline)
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
                Label(de ? "Cross-Play Server" : "Cross-Play Server", systemImage: "network")
                    .font(.headline)
                Text(de ? "iOS + Android + Windows dieselbe URL" : "Same URL for iOS + Android + Windows")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                TextField("ws://… oder wss://…", text: $appState.serverURL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(.footnote)
            }
        }
    }
}
