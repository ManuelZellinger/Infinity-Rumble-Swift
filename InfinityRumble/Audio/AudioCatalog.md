# Audio Assets

Place **mono** WAVs in app bundle folder `Audio/Mono/` (best for spatial / Atmos pipelines).

| File | Event |
|------|--------|
| 01_ui_neon_glass_click_mono_source_48k_24bit | UI |
| 02_menu_open_whoosh_mono_source_48k_24bit | Menu |
| 03_reward_collect_crystalline_chime_mono_source_48k_24bit | Reward |
| 04_energy_blaster_shot_mono_source_48k_24bit | Schuss |
| 05_boxing_glove_punch_neon_spark_mono_source_48k_24bit | Box |
| 06_shield_activate_glass_shimmer_mono_source_48k_24bit | Schild |
| 07_player_hit_damage_blip_mono_source_48k_24bit | Treffer |
| 08_ball_burst_cartoon_energy_mono_source_48k_24bit | Tod/Burst |
| 09_color_paint_splash_mono_source_48k_24bit | Farbe |
| 10_arena_shrink_warning_three_pulses_mono_source_48k_24bit | Schrumpf |
| 11_victory_triumphant_synth_stinger_mono_source_48k_24bit | Sieg |
| 12_defeat_soft_descending_tone_mono_source_48k_24bit | Niederlage |
| 13_loot_chest_magical_rising_shimmer_mono_source_48k_24bit | Truhe |

Stereo/96k variants optional for non-spatial music beds.

**Atmos:** iOS/tvOS/Vision routen Spatial über System (AirPods, HomePod, AVR).  
Ohne Spatial-Hardware → automatisches Stereo/Mono-Downmix durch AVAudioEngine.
