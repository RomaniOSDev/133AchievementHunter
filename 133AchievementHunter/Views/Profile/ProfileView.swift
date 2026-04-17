//
//  ProfileView.swift
//  133AchievementHunter
//

import SwiftUI
import UniformTypeIdentifiers

struct ProfileView: View {
    @ObservedObject var viewModel: AchievementHunterViewModel
    @State private var showEditProfileSheet = false
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var backupDocument = JSONBackupDocument(data: Data())
    @State private var showImportConfirm = false
    @State private var pendingImportData: Data?

    var body: some View {
        NavigationStack {
            ZStack {
                HunterDesign.ScreenBackground()
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.hunterComplete.opacity(0.45), Color.hunterComplete.opacity(0.1)],
                                        center: .center,
                                        startRadius: 10,
                                        endRadius: 70
                                    )
                                )
                                .frame(width: 100, height: 100)
                                .overlay(
                                    Circle()
                                        .stroke(
                                            LinearGradient(
                                                colors: [.hunterRare.opacity(0.5), .hunterComplete.opacity(0.35)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 2
                                        )
                                )
                                .shadow(color: .black.opacity(0.45), radius: 16, y: 8)

                            Image(systemName: "person.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(
                                    LinearGradient(colors: [.hunterRare, .hunterComplete], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .shadow(color: .hunterRare.opacity(0.35), radius: 6, y: 2)
                        }

                        Text(viewModel.userProfile.username)
                            .font(.title2)
                            .bold()
                            .foregroundStyle(
                                LinearGradient(colors: [.white, Color.white.opacity(0.9)], startPoint: .leading, endPoint: .trailing)
                            )
                            .shadow(color: .black.opacity(0.4), radius: 2, y: 1)

                        HStack(spacing: 20) {
                            VStack {
                                Text("\(viewModel.userProfile.gamerScore)")
                                    .font(.title2)
                                    .bold()
                                    .foregroundStyle(
                                        LinearGradient(colors: [.hunterRare, .hunterRare.opacity(0.9)], startPoint: .top, endPoint: .bottom)
                                    )
                                    .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
                                Text("GamerScore")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }

                            VStack {
                                Text("\(viewModel.userProfile.totalGames)")
                                    .font(.title2)
                                    .bold()
                                    .foregroundStyle(
                                        LinearGradient(colors: [.hunterComplete, .hunterComplete.opacity(0.9)], startPoint: .top, endPoint: .bottom)
                                    )
                                    .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
                                Text("Games")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }

                            VStack {
                                Text(String(format: "%.1f%%", viewModel.userProfile.completionRate))
                                    .font(.title2)
                                    .bold()
                                    .foregroundStyle(
                                        LinearGradient(colors: [.hunterRare, .hunterComplete], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
                                Text("Completion")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding()

                    Button {
                        showEditProfileSheet = true
                    } label: {
                        Text("Edit profile")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.hunterRare, .hunterRare.opacity(0.88)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .foregroundColor(.hunterBackground)
                            .cornerRadius(12)
                            .shadow(color: .hunterRare.opacity(0.45), radius: 14, y: 6)
                    }
                    .padding(.horizontal)

                    NavigationLink {
                        SettingsView()
                    } label: {
                        HStack {
                            Image(systemName: "gearshape.fill")
                                .foregroundStyle(
                                    LinearGradient(colors: [.hunterRare, .hunterComplete], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                            Text("Settings")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.white)
                            Spacer()
                        }
                        .padding()
                        .background(HunterDesign.ElevatedCardBackground(accent: .hunterComplete, cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Backup")
                            .font(.headline)
                            .foregroundStyle(
                                LinearGradient(colors: [.hunterRare, .hunterComplete], startPoint: .leading, endPoint: .trailing)
                            )
                            .shadow(color: .black.opacity(0.35), radius: 1, y: 1)

                        Text("Export or import JSON. Screenshots are embedded as Base64. Import replaces all data on this device.")
                            .font(.caption)
                            .foregroundColor(.gray)

                        Button {
                            let enc = JSONEncoder()
                            enc.outputFormatting = .prettyPrinted
                            if let data = try? enc.encode(viewModel.exportPayload()) {
                                backupDocument = JSONBackupDocument(data: data)
                                showExporter = true
                            }
                        } label: {
                            Label("Export JSON backup", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundStyle(
                                    LinearGradient(colors: [.hunterRare, .hunterRare.opacity(0.95)], startPoint: .leading, endPoint: .trailing)
                                )
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.hunterComplete.opacity(0.22), Color.black.opacity(0.45)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(Color.hunterRare.opacity(0.45), lineWidth: 1)
                                        )
                                )
                                .shadow(color: .black.opacity(0.35), radius: 10, y: 5)
                        }

                        Button {
                            showImporter = true
                        } label: {
                            Label("Import JSON backup", systemImage: "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundStyle(
                                    LinearGradient(colors: [.hunterComplete, .hunterComplete.opacity(0.9)], startPoint: .leading, endPoint: .trailing)
                                )
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.hunterComplete.opacity(0.18), Color.black.opacity(0.4)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(Color.hunterComplete.opacity(0.45), lineWidth: 1)
                                        )
                                )
                                .shadow(color: .black.opacity(0.35), radius: 10, y: 5)
                        }
                    }
                    .padding()
                    .background(HunterDesign.SectionPanelBackground(accent: .hunterRare))
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Profile")
            .foregroundColor(.white)
            .toolbarBackground(Color.hunterBackground.opacity(0.92), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showEditProfileSheet) {
                EditProfileView(viewModel: viewModel)
            }
            .fileExporter(
                isPresented: $showExporter,
                document: backupDocument,
                contentType: .json,
                defaultFilename: "achievement-backup"
            ) { _ in }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case let .success(urls):
                    guard let url = urls.first else { return }
                    let ok = url.startAccessingSecurityScopedResource()
                    defer {
                        if ok { url.stopAccessingSecurityScopedResource() }
                    }
                    if let data = try? Data(contentsOf: url) {
                        pendingImportData = data
                        showImportConfirm = true
                    }
                case .failure:
                    break
                }
            }
            .alert("Replace all data?", isPresented: $showImportConfirm) {
                Button("Cancel", role: .cancel) {
                    pendingImportData = nil
                }
                Button("Import", role: .destructive) {
                    if let data = pendingImportData,
                       let payload = try? JSONDecoder().decode(ExportPayload.self, from: data) {
                        viewModel.importPayload(payload)
                    }
                    pendingImportData = nil
                }
            } message: {
                Text("This will replace games, achievements, goals, groups, planner, and profile.")
            }
        }
    }
}
