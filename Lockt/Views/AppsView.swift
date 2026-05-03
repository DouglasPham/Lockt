import SwiftUI

/// Apps tab — add/remove earn & fun apps. Locked once balance > 0.
struct AppsView: View {
    @ObservedObject var appList: AppListManager
    @ObservedObject var session: SessionManager

    @State private var showAddEarnSheet = false
    @State private var showAddFunSheet = false

    private var isLocked: Bool {
        appList.isLocked(balance: session.totalEarnedMinutes)
    }

    var body: some View {
        List {
            // Lock banner
            if isLocked {
                Section {
                    HStack(spacing: 10) {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.orange)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Editing locked")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(Theme.primaryText)
                            Text("You've earned minutes today. Reset your balance in Settings to edit apps.")
                                .font(.caption)
                                .foregroundColor(Theme.secondaryText)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            // MARK: - Earn Apps
            Section {
                ForEach(appList.earnApps) { app in
                    appRow(app: app, isEarn: true)
                }
                .onDelete { offsets in
                    if !isLocked { appList.removeEarnApp(at: offsets) }
                }

                if !isLocked {
                    Button {
                        showAddEarnSheet = true
                    } label: {
                        Label("Add Earn App", systemImage: "plus.circle.fill")
                            .foregroundColor(Theme.earnButtonText)
                    }
                }
            } header: {
                Text("Earn Apps")
            } footer: {
                Text("Time spent in these apps earns balance minutes.")
                    .font(.caption2)
            }

            // MARK: - Fun Apps
            Section {
                ForEach(appList.funApps) { app in
                    appRow(app: app, isEarn: false)
                }
                .onDelete { offsets in
                    if !isLocked { appList.removeFunApp(at: offsets) }
                }

                if !isLocked {
                    Button {
                        showAddFunSheet = true
                    } label: {
                        Label("Add Fun App", systemImage: "plus.circle.fill")
                            .foregroundColor(Theme.openButtonText)
                    }
                }
            } header: {
                Text("Fun Apps")
            } footer: {
                Text("These apps consume your earned balance.")
                    .font(.caption2)
            }
        }
        .navigationTitle("Apps")
        .environment(\.editMode, .constant(isLocked ? .inactive : .active))
        .sheet(isPresented: $showAddEarnSheet) {
            AddAppSheet(
                title: "Add Earn App",
                availableApps: appList.availableEarnApps()
            ) { app in
                appList.addEarnApp(app)
            }
        }
        .sheet(isPresented: $showAddFunSheet) {
            AddAppSheet(
                title: "Add Fun App",
                availableApps: appList.availableFunApps()
            ) { app in
                appList.addFunApp(app)
            }
        }
    }

    // MARK: - Row

    private func appRow(app: TrackedApp, isEarn: Bool) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isEarn ? Theme.earnButtonBg : Theme.openButtonBg)
                    .frame(width: 40, height: 40)
                Image(systemName: app.icon)
                    .foregroundColor(isEarn ? Theme.earnButtonText : Theme.openButtonText)
            }

            Text(app.name)
                .foregroundColor(Theme.primaryText)

            Spacer()

            if isLocked {
                Image(systemName: "lock.fill")
                    .font(.caption)
                    .foregroundColor(.secondary.opacity(0.4))
            }
        }
        .deleteDisabled(isLocked)
    }
}

// MARK: - Add App Sheet

private struct AddAppSheet: View {
    let title: String
    let availableApps: [TrackedApp]
    let onAdd: (TrackedApp) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private var filtered: [TrackedApp] {
        if searchText.isEmpty { return availableApps }
        return availableApps.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if filtered.isEmpty {
                    ContentUnavailableView(
                        "No apps available",
                        systemImage: "app.dashed",
                        description: Text("All apps are already added.")
                    )
                } else {
                    ForEach(filtered) { app in
                        Button {
                            onAdd(app)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Theme.earnButtonBg)
                                        .frame(width: 40, height: 40)
                                    Image(systemName: app.icon)
                                        .foregroundColor(Theme.earnButtonText)
                                }
                                Text(app.name)
                                    .foregroundColor(Theme.primaryText)
                                Spacer()
                                Image(systemName: "plus.circle")
                                    .foregroundColor(Theme.balanceAccent)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search apps")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
