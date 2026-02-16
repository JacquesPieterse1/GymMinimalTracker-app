//
//  LogView.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import SwiftUI
import SwiftData

struct LogView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HomeViewModel?
    @FocusState private var isEditorFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // MARK: - Header
                        VStack(alignment: .leading, spacing: 4) {
                            Text("What did you lift today?")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 8)

                        // MARK: - Text Editor
                        TextEditor(text: Binding(
                            get: { viewModel?.inputText ?? "" },
                            set: { viewModel?.inputText = $0 }
                        ))
                        .focused($isEditorFocused)
                        .frame(minHeight: 180)
                        .scrollContentBackground(.hidden)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(alignment: .topLeading) {
                            if viewModel?.inputText.isEmpty ?? true {
                                Text("Bench press 3x5 120kg\nSquat 5x5 100kg\nOHP 3x8 40kg")
                                    .foregroundStyle(.tertiary)
                                    .padding(16)
                                    .allowsHitTesting(false)
                            }
                        }

                        // MARK: - Helper
                        Text("One exercise per line. Formats: \"3x5 80kg\", \"3 sets 80kg\", \"3x5 @80kg\"")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        // MARK: - Messages
                        if let success = viewModel?.successMessage {
                            Label(success, systemImage: "checkmark.circle.fill")
                                .font(.subheadline)
                                .foregroundStyle(.green)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        if let error = viewModel?.errorMessage {
                            Label(error, systemImage: "exclamationmark.triangle.fill")
                                .font(.subheadline)
                                .foregroundStyle(.red)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        if let vm = viewModel, !vm.lineErrors.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(vm.lineErrors, id: \.line) { item in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(.red)
                                            .font(.caption)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.text)
                                                .font(.caption)
                                                .fontWeight(.medium)
                                            Text(item.error)
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // MARK: - Save Button
                VStack(spacing: 0) {
                    Divider()
                    Button {
                        save()
                    } label: {
                        Text("Save")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(viewModel?.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                }
                .background(.bar)
            }
            .navigationTitle("Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isEditorFocused = false }
                }
            }
            .onAppear {
                if viewModel == nil {
                    viewModel = HomeViewModel(modelContext: modelContext)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: viewModel?.successMessage)
            .animation(.easeInOut(duration: 0.25), value: viewModel?.errorMessage)
        }
    }

    private func save() {
        guard let viewModel else { return }
        isEditorFocused = false
        viewModel.addEntries(fromText: viewModel.inputText)
    }
}

// Keep ContentView as an alias so previews/existing references still work
struct ContentView: View {
    var body: some View {
        MainTabView()
    }
}

#Preview {
    LogView()
        .modelContainer(PersistenceController.preview.container)
}
