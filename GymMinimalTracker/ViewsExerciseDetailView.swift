//
//  ExerciseDetailView.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import SwiftUI
import SwiftData
import Charts

struct ExerciseDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: ExerciseDetailViewModel?
    @Binding var path: NavigationPath

    let exerciseName: String

    var body: some View {
        List {
            if let vm = viewModel, !vm.entries.isEmpty {
                // MARK: - Chart
                Section {
                    let data = vm.chartDataPoints()
                    Chart {
                        ForEach(data, id: \.id) { point in
                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("Weight", point.weight)
                            )
                            .interpolationMethod(.catmullRom)

                            PointMark(
                                x: .value("Date", point.date),
                                y: .value("Weight", point.weight)
                            )
                            .symbolSize(30)

                            AreaMark(
                                x: .value("Date", point.date),
                                y: .value("Weight", point.weight)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue.opacity(0.12), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .interpolationMethod(.catmullRom)
                        }
                    }
                    .chartYAxisLabel(vm.entries.first?.unit ?? "kg")
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                            AxisGridLine()
                            AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                    .frame(height: 200)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                } header: {
                    Text("Progress")
                }

                // MARK: - Stats
                Section {
                    if let pr = vm.personalRecord() {
                        LabeledContent("PR") {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(pr.weightDisplay)
                                    .fontWeight(.semibold)
                                Text(pr.performedAt.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    if let recent = vm.mostRecentEntry() {
                        LabeledContent("Last Session") {
                            Text("\(recent.setsRepsDisplay) @\(recent.weightDisplay)")
                        }
                    }

                    LabeledContent("Sessions", value: "\(vm.totalWorkouts())")
                    LabeledContent("Trend", value: vm.weightTrend())
                }

                // MARK: - History
                Section {
                    ForEach(vm.entries) { entry in
                        Button {
                            path.append(AppRoute.editEntry(entry))
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(entry.setsRepsDisplay) @ \(entry.weightDisplay)")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Text(entry.performedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if entry.id == vm.personalRecord()?.id {
                                    Text("PR")
                                        .font(.caption2)
                                        .fontWeight(.bold)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(.yellow.opacity(0.3))
                                        .clipShape(Capsule())
                                }
                                Image(systemName: "chevron.right")
                                    .font(.caption2)
                                    .foregroundStyle(.quaternary)
                            }
                        }
                        .tint(.primary)
                    }
                } header: {
                    Text("History")
                }
            } else {
                ContentUnavailableView {
                    Label("No Entries", systemImage: "figure.strengthtraining.traditional")
                } description: {
                    Text("Log a \(exerciseName) workout to see your progress here.")
                }
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle(exerciseName)
        .onAppear {
            if viewModel == nil {
                viewModel = ExerciseDetailViewModel(
                    exerciseName: exerciseName,
                    modelContext: modelContext
                )
            } else {
                viewModel?.refresh()
            }
        }
    }
}

#Preview {
    NavigationStack {
        ExerciseDetailView(
            path: .constant(NavigationPath()),
            exerciseName: "Bench press"
        )
    }
    .modelContainer(PersistenceController.preview.container)
}
