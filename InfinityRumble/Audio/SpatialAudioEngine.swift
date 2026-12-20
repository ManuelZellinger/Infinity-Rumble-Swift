import Foundation
import AVFoundation
import CoreGraphics

/// Millimeter-precise positional SFX. Mono sources → AVAudioEnvironmentNode.
/// Atmos/Spatial when hardware supports it; automatic stereo/mono downmix otherwise.
@MainActor
final class SpatialAudioEngine {
    static let shared = SpatialAudioEngine()

    private let engine = AVAudioEngine()
    private let environment = AVAudioEnvironmentNode()
    private var players: [String: AVAudioPlayerNode] = [:]
    private var buffers: [String: AVAudioPCMBuffer] = [:]
    private var started = false

    /// 1.0 = positions in meters. Arena pixels → mm via scale.
    private let metersPerPixel: Float = 0.001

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
            // .default allows system Spatial/Atmos route when available
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch { /* non-fatal */ }

        engine.attach(environment)
        let mono = AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 1)
        engine.connect(environment, to: engine.mainMixerNode, format: nil)
        environment.renderingAlgorithm = .auto
        environment.distanceAttenuationParameters.distanceAttenuationModel = .inverse
        environment.distanceAttenuationParameters.referenceDistance = 0.15 // 15 cm
        environment.distanceAttenuationParameters.maximumDistance = 25
        environment.distanceAttenuationParameters.rolloffFactor = 1.2
        environment.listenerPosition = .init(x: 0, y: 0, z: 0)
        environment.listenerAngularOrientation = .init(yaw: 0, pitch: 0, roll: 0)

        SFX.allCases.forEach { preload($0.rawValue) }

        do {
            try engine.start()
            started = true
        } catch {
            started = false
        }
        _ = mono
    }

    private func preload(_ name: String) {
        let url =
            Bundle.main.url(forResource: name, withExtension: "wav")
            ?? Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Audio/Mono")
        guard let url,
              let file = try? AVAudioFile(forReading: url) else { return }
        let format = file.processingFormat
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length)) else { return }
        do { try file.read(into: buffer) } catch { return }
        buffers[name] = buffer

        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: environment, format: format)
        player.position = .init(x: 0, y: 0, z: 0)
        players[name] = player
    }

    /// Position in **meters** relative to listener (1 mm = 0.001 m).
    func play(_ sfx: SFX, xMeters: Float = 0, yMeters: Float = 0, zMeters: Float = 0, volume: Float = 1) {
        if !started { start() }
        guard let player = players[sfx.rawValue], let buffer = buffers[sfx.rawValue] else { return }
        player.position = AVAudio3DPoint(x: xMeters, y: yMeters, z: zMeters)
        player.volume = max(0, min(1, volume))
        if player.isPlaying { player.stop() }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        if !player.isPlaying { player.play() } else { player.play() }
    }

    /// Millimeter offsets relative to listener.
    func playMM(_ sfx: SFX, xMM: Float, yMM: Float = 0, zMM: Float, volume: Float = 1) {
        play(sfx, xMeters: xMM * 0.001, yMeters: yMM * 0.001, zMeters: zMM * 0.001, volume: volume)
    }

    /// SpriteKit/arena points → mm-accurate relative audio (Y up in audio = slight height).
    func playAtArena(sfx: SFX, world: CGPoint, listener: CGPoint, heightMM: Float = 0) {
        let dxPx = Float(world.x - listener.x)
        let dyPx = Float(world.y - listener.y)
        // Screen Y → world -Z (forward); scale px → meters via mm precision
        let xM = dxPx * metersPerPixel
        let zM = -dyPx * metersPerPixel
        let yM = heightMM * 0.001
        play(sfx, xMeters: xM, yMeters: yM, zMeters: zM)
    }

    func setListenerYawDegrees(_ yaw: Float) {
        environment.listenerAngularOrientation = AVAudio3DAngularOrientation(yaw: yaw, pitch: 0, roll: 0)
    }

    func setListenerPosition(x: Float, y: Float, z: Float) {
        environment.listenerPosition = AVAudio3DPoint(x: x, y: y, z: z)
    }
}
