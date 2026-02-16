//
//  EditEntryView.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import SwiftUI
import SwiftData

struct EditEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: EditEntryViewModel?
    @State private var showDeleteConfirmation = false
    @State private var showDiscardConfirmation = false

    let entry: WorkoutEntry

    var body: some View {
        Form {
            // MARK: - Summary
            if let vm = viewModel {
                Section {
                    Label(vm.displaySummary(), systemImage: "figure.strengthtraining.traditional")
                        .font(.headline)
                } header: {
                    Text("Summary")
                }
            }

            // MARK: - Exercise
            Section {
                TextField("Exercise name", text: Binding(
                    get: { viewModel?.exerciseName ?? "" },
                    set: { viewModel?.exerciseName = $0 }
                ))
            } header: {
                Text("Exercise")
            }

            // MARK: - Sets & Reps
            Section {
                Stepper(
                    "Sets: \(viewModel?.sets ?? 0)",
                    value: Binding(
                        get: { viewModel?.sets ?? 1 },
                        set: { viewModel?.sets = $0 }
                    ),
                    in: 1...99
                )

                Stepper(
                    "Reps: \(viewModel?.reps ?? 0)",
                    value: Binding(
                        get: { viewModel?.reps ?? 1 },
                        set: { viewModel?.reps = $0 }
                    ),
                    in: 1...999
                )
            } header: {
                Text("Sets & Reps")
            }

            // MARK: - Weight
            Section {
                HStack {
                    TextField("Weight", value: Binding(
                        get: { viewModel?.weight ?? 0 },
                        set: { viewModel?.weight = $0 }
                    ), format: .number)
                    .keyboardType(.decimalPad)

                    Button(viewModel?.unit ?? "kg") {
                        viewModel?.toggleUnit()
                    }
                    .buttonStyle(.bordered)
                }
            } header: {
                Text("Weight")
            }

            // MARK: - Date & Notes
            Section {
                DatePicker(
                    "Performed",
                    selection: Binding(
                        get: { viewModel?.performedAt ?? Date() },
                        set: { viewModel?.performedAt = $0 }
                    ),
                    displayedComponents: [.date, .hourAndMinute]
                )

                TextField("Notes (optional)", text: Binding(
                    get: { viewModel?.notes ?? "" },
                    set: { viewModel?.notes = $0 }
                ), axis: .vertical)
                .lineLimit(3...6)
            } header: {
                Text("Details")
            }

            // MARK: - Error
            if let error = viewModel?.errorMessage {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }

            // MARK: - Actions
            Section {
                Button {
                    if viewModel?.saveChanges() == true {
                        dismiss()
                    }
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Save Changes")
                    }
                    .frame(maxWidth: .infinity)
                }
                .disabled(!(viewModel?.hasUnsavedChanges() ?? false))

                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "trash.fill")
                        Text("Delete Entry")
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle("Edit Entry")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(viewModel?.hasUnsavedChanges() ?? false)
        .toolbar {
            if viewModel?.hasUnsavedChanges() ?? false {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showDiscardConfirmation = true
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete this entry?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if viewModel?.deleteEntry() == true {
                    dismiss()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove \"\(viewModel?.displaySummary() ?? "this entry")\". This action cannot be undone.")
        }
        .confirmationDialog(
            "Discard changes?",
            isPresented: $showDiscardConfirmation,
            titleVisibility: .visible
        ) {
            Button("Discard", role: .destructive) {
                dismiss()
            }
            Button("Keep Editing", role: .cancel) {}
        } message: {
            Text("You have unsaved changes that will be lost.")
        }
        .onAppear {
            if viewModel == nil {
                viewModel = EditEntryViewModel(entry: entry, modelContext: modelContext)
            }
        }
    }
}

#Preview {
    let controller = PersistenceController.preview
    let entry = WorkoutEntry(
        exerciseName: "Bench press",
        sets: 3,
        reps: 5,
        weight: 100,
        unit: "kg",
        rawInput: "Bench press 3x5 100kg"
    )
    controller.container.mainContext.insert(entry)

    return NavigationStack {
        EditEntryView(entry: entry)
    }
    .modelContainer(controller.container)
}
