import SwiftUI

struct FriendsView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @State private var showCreate = false
    @State private var first = ""
    @State private var last = ""
    @State private var showQR = false
    @State private var showScanner = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()
            if appState.profile == nil {
                accountGate
            } else {
                mainContent
            }
        }
        .navigationTitle(appState.language == "de" ? "Freunde" : "Friends")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreate) { createSheet }
        .sheet(isPresented: $showQR) { QRShareView(payload: qrPayload) }
    }

    private var accountGate: some View {
        VStack(spacing: 20) {
            Text(appState.language == "de"
                 ? "Account erstellen (Vorname + Nachname)"
                 : "Create account (first + last name)")
                .multilineTextAlignment(.center)
                .font(.headline)
            Button(appState.language == "de" ? "Account anlegen" : "Create account") {
                showCreate = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.cyan)
        }
        .padding()
        .irGlass(cornerRadius: 24)
        .padding(24)
    }

    private var mainContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                profileCard
                rankingCard
                HStack(spacing: 12) {
                    Button {
                        showQR = true
                    } label: {
                        Label("QR", systemImage: "qrcode")
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .irGlass(cornerRadius: 16)

                    Button {
                        // Scanner: AVFoundation integration point
                        showScanner = true
                    } label: {
                        Label(appState.language == "de" ? "Scannen" : "Scan", systemImage: "camera.viewfinder")
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .irGlass(cornerRadius: 16)
                }
            }
            .padding(20)
        }
    }

    private var profileCard: some View {
        GlassCard {
            HStack(spacing: 16) {
                Circle()
                    .fill(LinearGradient(colors: [.cyan, .purple], startPoint: .top, endPoint: .bottom))
                    .frame(width: 64, height: 64)
                    .overlay(Text(String(appState.profile?.firstName.prefix(1) ?? "?"))
                        .font(.title.bold()).foregroundStyle(.white))
                VStack(alignment: .leading) {
                    Text(appState.profile?.displayName ?? "")
                        .font(.title3.bold())
                    Text("Face \(appState.profile?.faceId ?? 0) · Pattern \(appState.profile?.patternId ?? 0)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
        }
    }

    private var rankingCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(appState.language == "de" ? "Freunde & Rangliste" : "Friends & ranking")
                    .font(.headline)
                if appState.friends.isEmpty {
                    Text(appState.language == "de" ? "Noch keine Freunde — QR teilen oder scannen." : "No friends yet — share or scan QR.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach($appState.friends) { $f in
                        HStack {
                            Text(f.name)
                            Spacer()
                            Button {
                                f.selected.toggle()
                                appState.save()
                            } label: {
                                Image(systemName: f.selected ? "minus.circle.fill" : "plus.circle.fill")
                                    .foregroundStyle(f.selected ? .red : .green)
                                    .font(.title2)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }

    private var createSheet: some View {
        NavigationStack {
            Form {
                TextField(appState.language == "de" ? "Vorname" : "First name", text: $first)
                TextField(appState.language == "de" ? "Nachname" : "Last name", text: $last)
            }
            .navigationTitle(appState.language == "de" ? "Account" : "Account")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(appState.language == "de" ? "Speichern" : "Save") {
                        guard !first.trimmingCharacters(in: .whitespaces).isEmpty,
                              !last.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        appState.profile = PlayerProfile(
                            firstName: first.trimmingCharacters(in: .whitespaces),
                            lastName: last.trimmingCharacters(in: .whitespaces),
                            faceId: 0,
                            patternId: 0
                        )
                        appState.save()
                        showCreate = false
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button(appState.language == "de" ? "Abbrechen" : "Cancel") { showCreate = false }
                }
            }
        }
    }

    private var qrPayload: String {
        guard let p = appState.profile else { return "" }
        return "infinity-rumble://friend?\(p.firstName)%20\(p.lastName)"
    }
}

struct QRShareView: View {
    let payload: String
    var body: some View {
        VStack(spacing: 20) {
            Text("QR Code")
                .font(.headline)
            // Placeholder: integrate CoreImage CIFilter.qrCodeGenerator in production
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .frame(width: 220, height: 220)
                .overlay(Text(payload).font(.caption2).padding())
            Text(payload)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding()
        }
        .padding()
    }
}
