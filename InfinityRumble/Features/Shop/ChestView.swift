import SwiftUI

struct ChestView: View {
    @EnvironmentObject private var appState: AppState
    @State private var openType: ChestType?
    private var de: Bool { appState.language == "de" }

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 16) {
                    Text(de
                          ? "Wische die Truhe nach oben — nicht unbegrenzt, nur wenn du Kübel-Meilensteine hast."
                          : "Swipe chests up — only when you earned bucket milestones.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    chestTile(
                        type: .star,
                        title: "Star Drop",
                        subtitle: de ? "Alle 10 Farbkübel · 1 Item" : "Every 10 buckets · 1 item",
                        count: appState.starChests,
                        colors: [.cyan, .blue]
                    )

                    chestTile(
                        type: .big,
                        title: "Big Box",
                        subtitle: de ? "Alle 100 Kübel · 1–20 Items" : "Every 100 buckets · 1–20 items",
                        count: appState.bigChests,
                        colors: [.purple, .orange]
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text(de ? "Seltenheiten" : "Rarities").font(.headline)
                        ForEach(ItemRarity.allCases) { r in
                            HStack {
                                Capsule().fill(r.background).frame(width: 48, height: 18)
                                Text(r.title(de)).font(.caption.weight(.semibold))
                                Spacer()
                            }
                        }
                        Text(de
                              ? "Legendär = bessere Chancen. Anzahl in der Big Box bleibt zufällig 1–20."
                              : "Legendary = better odds. Big Box count stays random 1–20.")
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                    .padding(14)
                    .irGlass(16)
                }
                .padding(16)
            }

            if let t = openType {
                ChestOpenView(chestType: t) {
                    openType = nil
                }
                .transition(.opacity)
                .zIndex(10)
            }
        }
        .navigationTitle(de ? "Truhen" : "Chests")
        .navigationBarTitleDisplayMode(.inline)
        .animation(.easeOut(duration: 0.2), value: openType != nil)
    }

    private func chestTile(type: ChestType, title: String, subtitle: String, count: Int, colors: [Color]) -> some View {
        Button {
            guard count > 0 else { return }
            openType = type
            Haptics.light()
        } label: {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 72, height: 72)
                    .overlay(
                        Image(systemName: type == .big ? "shippingbox.fill" : "star.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                    )
                    .shadow(color: colors.first?.opacity(0.45) ?? .clear, radius: 12)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary)
                    Text(de ? "Verfügbar: \(count)" : "Available: \(count)")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(count > 0 ? .green : .secondary)
                }
                Spacer()
                Image(systemName: "hand.draw.fill")
                    .foregroundStyle(.secondary)
            }
            .padding(14)
            .contentShape(Rectangle())
        }
        .buttonStyle(ScalePressStyle())
        .irGlass(18)
        .opacity(count > 0 ? 1 : 0.55)
        .disabled(count <= 0)
    }
}
