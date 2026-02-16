//
//  HistoryView.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HomeViewModel?
    @State private var recentEntries: [WorkoutEntry] = []
    @State private var exerciseNames: [String] = []
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if recentEntries.isEmpty && exerciseNames.isEmpty {
                    ContentUnavailableView {
                        Label("No History", systemImage: "clock")
                    } description: {
                        Text("Workouts you log will appear here.")
                    }
                } else {
                    List {
                        // MARK: - Recent
                        if !recentEntries.isEmpty {
                            Section {
                                ForEach(recentEntries) { entry in
                                    Button {
                                        path.append(AppRoute.editEntry(entry))
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(entry.displaySummary)
                                                    .font(.subheadline)
                                                    .fontWeight(.medium)
                                                Text(entry.performedAt.formatted(date: .abbreviated, time: .shortened))
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.caption2)
                                                .foregroundStyle(.quaternary)
                                        }
                                    }
                                    .tint(.primary)
                                }
                            } header: {
                                Text("Recent")
                            }
                        }

                        // MARK: - Exercises
                        if !exerciseNames.isEmpty {
                            Section {
                                ForEach(exerciseNames, id: \.self) { name in
                                    Button {
                                        path.append(AppRoute.exerciseDetail(name))
                                    } label: {
                                        HStack {
                                            Text(name)
                                            Spacer()
                                            Text("\(viewModel?.entryCount(for: name) ?? 0)")
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                            Image(systemName: "chevron.right")
                                                .font(.caption2)
                                                .foregroundStyle(.quaternary)
                                        }
                                    }
                                    .tint(.primary)
                                }
                            } header: {
                                Text("Exercises")
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .exerciseDetail(let name):
                    ExerciseDetailView(path: $path, exerciseName: name)
                case .editEntry(let entry):
                    EditEntryView(entry: entry)
                }
            }
            .onAppear {
                setupViewModel()
                refreshData()
            }
        }
    }

    private func setupViewModel() {
        if viewModel == nil {
            viewModel = HomeViewModel(modelContext: modelContext)
        }
    }

    private func refreshData() {
        guard let viewModel else { return }
        recentEntries = viewModel.fetchRecentEntries(limit: 20)
        exerciseNames = viewModel.fetchExerciseNames()
    }
}

#Preview {
    HistoryView()
        .modelContainer(PersistenceController.preview.container)
}
