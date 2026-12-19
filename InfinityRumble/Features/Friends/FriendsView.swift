import SwiftUI

struct FriendsView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @State private var showCreate = false
    @State private var first = ""
    @State private var last = ""
    @State private var showQR = false
    @State private var manualName = ""

    var body: some View {
        ZStack {
            Color.black.opacity(0.93).ignoresSafeArea()
            if appState.profile == nil {
                accountGate
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        profileCard
                        rankingCard
                        addManual
                        HStack(spacing: 10) {
                            Button { showQR = true } label: {
                                Label("QR", systemImage: "qrcode").frame(maxWidth: .infinity).padding()
                            }
                            .irGlass(16)
                            NavigationLink(value: AppScreen.qrScanner) {
                                Label(appState.t("Scannen", "Scan"), systemImage: "camera.viewfinder")
                                    .frame(maxWidth: .infinity).padding()
                            }
                            .irGlass(16)
                        }
                        NavigationLink(value: AppScreen.ballCustomizer) {
                            Label(appState.t("Kugel anpassen", "Customize ball"), systemImage: "circle.circle")
                                .frame(maxWidth: .infinity).padding()
                        }
                        .irGlass(16)
                    }
                    .padding(18)
                }
            }
        }
        .navigationTitle(appState.t("Freunde", "Friends"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreate) { createSheet }
        .sheet(isPresented: $showQR) {
            VStack(spacing: 16) {
                Text("QR").font(.headline)
                QRCodeView(payload: appState.friendPayload())
                ShareLink(item: appState.friendPayload()) {
                    Label(appState.t("Teilen", "Share"), systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.borderedProminent)
                .tint(.cyan)
                Text(appState.friendPayload()).font(.caption2).foregroundStyle(.secondary).padding(.horizontal)
            }
            .padding()
            .presentationDetents([.medium, .large])
        }
    }

    private var accountGate: some View {
        VStack(spacing: 16) {
            Text(appState.t("Account erstellen (Vorname + Nachname)", "Create account (first + last name)"))
                .multilineTextAlignment(.center).font(.headline)
            Button(appState.t("Account anlegen", "Create account")) { showCreate = true }
                .buttonStyle(.borderedProminent).tint(.cyan)
        }
        .padding().irGlass(24).padding(24)
    }

    private var profileCard: some View {
        GlassCard {
            HStack(spacing: 14) {
                BallPreview(face: appState.profile?.faceId ?? 0, pattern: appState.profile?.patternId ?? 0, teamColor: .cyan)
                    .frame(width: 64, height: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text(appState.profile?.displayName ?? "").font(.title3.bold())
                    Text("Face \(appState.profile?.faceId ?? 0) · Pattern \(appState.profile?.patternId ?? 0)")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
        }
    }

    private var rankingCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(appState.t("Freunde & Auswahl", "Friends & selection")).font(.headline)
                if appState.friends.isEmpty {
                    Text(appState.t("Noch keine Freunde — QR teilen oder scannen.", "No friends yet — share or scan QR."))
                        .font(.footnote).foregroundStyle(.secondary)
                } else {
                    ForEach($appState.friends) { $f in
                        HStack {
                            Text(f.name)
                            Spacer()
                            Button {
                                f.selected.toggle()
                                appState.save()
                                Haptics.light()
                            } label: {
                                Image(systemName: f.selected ? "minus.circle.fill" : "plus.circle.fill")
                                    .foregroundStyle(f.selected ? .red : .green)
                                    .font(.title2)
                            }
                        }
                    }
                }
            }
        }
    }

    private var addManual: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(appState.t("Freund hinzufügen", "Add friend")).font(.headline)
                HStack {
                    TextField("Name", text: $manualName).textFieldStyle(.roundedBorder)
                    Button(appState.t("Plus", "Add")) {
                        appState.addFriend(name: manualName)
                        manualName = ""
                    }
                    .buttonStyle(.borderedProminent).tint(.green)
                }
            }
        }
    }

    private var createSheet: some View {
        NavigationStack {
            Form {
                TextField(appState.t("Vorname", "First name"), text: $first)
                TextField(appState.t("Nachname", "Last name"), text: $last)
            }
            .navigationTitle("Account")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(appState.t("Abbrechen", "Cancel")) { showCreate = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(appState.t("Speichern", "Save")) {
                        let f = first.trimmingCharacters(in: .whitespaces)
                        let l = last.trimmingCharacters(in: .whitespaces)
                        guard !f.isEmpty, !l.isEmpty else { return }
                        appState.profile = PlayerProfile(firstName: f, lastName: l, faceId: 0, patternId: 0)
                        appState.save()
                        Haptics.success()
                        showCreate = false
                    }
                }
            }
        }
    }
}
