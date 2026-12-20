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
                    comfortSection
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
                Label("Liquid Glass", systemImage: "rectangle.on.rectangle.angled").font(.headline)
                Picker("", selection: $appState.glassVariant) {
                    ForEach(IRGlassPreset.allCases) { p in
                        Text(p.label(de)).tag(p.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var comfortSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label(de ? "Komfort / Motion" : "Comfort / motion", systemImage: "brain.head.profile")
                    .font(.headline)
                Text(de
                      ? "Weniger Kamerabewegung & Partikel — hilft gegen Unwohlsein (Vision Pro & schnelle Matches)."
                      : "Less camera motion & particles — helps with discomfort (Vision Pro & fast matches).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Toggle(de ? "Bewegung reduzieren" : "Reduce motion", isOn: $appState.reduceMotion)
                    .tint(.green)
                Toggle(de ? "Partikel" : "Particles", isOn: $appState.particles)
                    .tint(.green)
                    .disabled(appState.reduceMotion)
                if MotionComfort.systemReduceMotion {
                    Text(de ? "System: Bewegung reduzieren ist an" : "System Reduce Motion is on")
                        .font(.caption2).foregroundStyle(.orange)
                }
            }
        }
    }

    private var gameplaySection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Gameplay", systemImage: "gamecontroller").font(.headline)
                Toggle("Auto-Focus", isOn: $appState.autoFocus).tint(.green)
                Toggle("Auto-Shoot", isOn: $appState.autoShoot).tint(.green)
                Toggle(de ? "Schuss-Tracer" : "Shot tracers", isOn: $appState.tracers).tint(.green)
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
                Toggle(de ? "Soundeffekte" : "SFX", isOn: $appState.soundEffects).tint(.green)
                Toggle(de ? "Musik" : "Music", isOn: $appState.backgroundMusic).tint(.green)
            }
        }
    }

    private var appearanceSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label(de ? "Erscheinungsbild" : "Appearance", systemImage: "circle.lefthalf.filled").font(.headline)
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
                Label(de ? "Cross-Play Server" : "Cross-Play Server", systemImage: "network").font(.headline)
                TextField("ws://… / wss://…", text: $appState.serverURL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(.footnote)
            }
        }
    }
}
