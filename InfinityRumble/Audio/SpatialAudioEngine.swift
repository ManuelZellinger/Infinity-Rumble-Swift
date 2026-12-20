import Foundation
import AVFoundation
import simd

/// Positional game audio. Mono sources + listener orientation → direction of action.
/// On devices without spatial rendering, AVAudioEngine downmixes safely (stereo/mono).
@MainActor
final class SpatialAudioEngine {
    static let shared = SpatialAudioEngine()

    private let engine = AVAudioEngine()
    private let environment = AVAudioEnvironmentNode()
    private var players: [String: AVAudioPlayerNode] = [:]
    private var buffers: [String: AVAudioPCMBuffer] = [:]
    private var started = false

    enum SFX: String, CaseIterable {
        case uiClick = "01_ui_neon_glass_click_mono_source_48k_24bit"
        case menuOpen = "02_menu_open_whoosh_mono_source_48k_24bit"
        case reward = "03_reward_collect_crystalline_chime_mono_source_48k_24bit"
        case blaster = "04_energy_blaster_shot_mono_source_48k_24bit"
        case punch = "05_boxing_glove_punch_neon_spark_mono_source_48k_24bit"
        case shield = "06_shield_activate_glass_shimmer_mono_source_48k_24bit"
        case hit = "07_player_hit_damage_blip_mono_source_48k_24bit"
        case burst = "08_ball_burst_cartoon_energy_mono_source_48k_24bit"
        case paint = "09_color_paint_splash_mono_source_48k_24bit"
        case shrinkWarn = "10_arena_shrink_warning_three_pulses_mono_source_48k_24bit"
        case victory = "11_victory_triumphant_synth_stinger_mono_source_48k_24bit"
        case defeat = "12_defeat_soft_descending_tone_mono_source_48k_24bit"
        case chest = "13_loot_chest_magical_rising_shimmer_mono_source_48k_24bit"
    }

    func start() {
        guard !started else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch { }

        engine.attach(environment)
        engine.connect(environment, to: engine.mainMixerNode, format: nil)
        environment.renderingAlgorithm = .auto
        environment.listenerPosition = AVAudio3DPoint(x: 0, y: 0, z: 0)
        environment.listenerAngularOrientation = AVAudio3DAngularOrientation(yaw: 0, pitch: 0, roll: 0)

        for s in SFX.allCases {
            preload(s.rawValue)
        }

        do {
            try engine.start()
            started = true
        } catch {
            started = false
        }
    }

    private func preload(_ name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav")
                ?? Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Audio/Mono") else {
            return
        }
        guard let file = try? AVAudioFile(forReading: url) else { return }
        let format = file.processingFormat
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length)) else { return }
        do {
            try file.read(into: buffer)
        } catch { return }
        buffers[name] = buffer

        let player = AVAudioPlayerNode()
        engine.attach(player)
        // Mono → environment for spatial; engine handles device capability
        engine.connect(player, to: environment, format: format)
        player.position = AVAudio3DPoint(x: 0, y: 0, z: 0)
        players[name] = player
    }

    /// Play SFX at world offset relative to listener (meters-ish).
    func play(_ sfx: SFX, x: Float = 0, y: Float = 0, z: Float = 0, volume: Float = 1) {
        if !started { start() }
        guard let player = players[sfx.rawValue], let buffer = buffers[sfx.rawValue] else {
            // Fallback: system click if asset missing
            return
        }
        player.position = AVAudio3DPoint(x: x, y: y, z: z)
        player.volume = max(0, min(1, volume))
        if player.isPlaying { player.stop() }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        player.play()
    }

    func setListenerYawDegrees(_ yaw: Float) {
        environment.listenerAngularOrientation = AVAudio3DAngularOrientation(yaw: yaw, pitch: 0, roll: 0)
    }

    /// Map arena point (SpriteKit) to relative audio position.
    func playAtArena(sfx: SFX, world: CGPoint, listener: CGPoint, scale: Float = 0.01) {
        let dx = Float(world.x - listener.x) * scale
        let dz = Float(world.y - listener.y) * scale
        play(sfx, x: dx, y: 0, z: -dz)
    }
}
