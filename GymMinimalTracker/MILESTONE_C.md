# Gym Minimal Tracker - Milestone C

## ✅ Milestone C: ViewModels Complete

### What Was Built

#### 1. New Files Created
```
GymMinimalTracker/
├── ViewModels/
│   ├── HomeViewModel.swift                    ✨ NEW
│   ├── ExerciseDetailViewModel.swift          ✨ NEW
│   └── EditEntryViewModel.swift               ✨ NEW
└── Parsers/
    └── WorkoutParser.swift                    📝 FIXED (weight detection bug)
```

#### 2. HomeViewModel (`ViewModels/HomeViewModel.swift`)
**Purpose**: Manage home screen state and workout entry creation

**State Properties**:
- `inputText: String` - Current text input
- `errorMessage: String?` - Parse/save errors
- `isLoading: Bool` - Loading state

**Key Methods**:
- ✅ `addEntry(fromText:)` - Parse and save new workout entry
  - Parses text using WorkoutParser
  - Creates WorkoutEntry from ParsedWorkout
  - Saves to SwiftData
  - Clears input on success
  - Returns bool for success/failure
  
- ✅ `fetchRecentEntries(limit:)` - Get recent workout entries
  - Uses FetchDescriptor with sorting
  - Sorted by performedAt descending
  - Configurable limit (default: 10)
  
- ✅ `fetchExerciseNames()` - Get unique exercise names
  - Returns alphabetically sorted list
  - Useful for exercise list/picker
  
- ✅ `entryCount(for:)` - Count entries for specific exercise
  - Uses Predicate for filtering
  - Returns Int count

- ✅ `clearError()` - Clear error messages

**Architecture**:
- Uses `@Observable` macro (modern Swift)
- Dependency injection for ModelContext
- Clean separation of concerns

#### 3. ExerciseDetailViewModel (`ViewModels/ExerciseDetailViewModel.swift`)
**Purpose**: Manage exercise detail view with statistics and history

**State Properties**:
- `exerciseName: String` - Name of exercise
- `entries: [WorkoutEntry]` - All entries for this exercise
- `isLoading: Bool` - Loading state
- `errorMessage: String?` - Error messages

**Key Methods**:

**Data Loading**:
- ✅ `loadEntries()` - Fetch all entries for exercise
  - Uses Predicate to filter by exerciseName
  - Sorted by performedAt descending
  - Called on init

**Statistics**:
- ✅ `personalRecord()` - Get PR entry
  - Returns entry with max weight
  
- ✅ `personalRecordDisplay()` - Formatted PR string
  - Returns "120kg" or "N/A"
  
- ✅ `mostRecentEntry()` - Get latest entry
  
- ✅ `totalVolume()` - Calculate total volume
  - Formula: Σ(sets × reps × weight)
  
- ✅ `totalWorkouts()` - Count of workouts
  
- ✅ `weightTrend()` - Analyze progress trend
  - Compares recent 5 vs older 5 entries
  - Returns "📈 Improving", "📉 Declining", or "➡️ Stable"
  - Shows percentage change

**Chart Data**:
- ✅ `entriesGroupedByDate()` - Group entries by day
  - Returns `[Date: [WorkoutEntry]]`
  
- ✅ `maxWeightPerDate()` - Weight progression data
  - Returns `[(date: Date, weight: Double)]`
  - Sorted by date ascending
  - Perfect for Swift Charts

**Refresh**:
- ✅ `refresh()` - Reload data after modifications

**Architecture**:
- Uses `@Observable` macro
- Immutable exerciseName
- Rich statistics and analytics

#### 4. EditEntryViewModel (`ViewModels/EditEntryViewModel.swift`)
**Purpose**: Manage editing and deleting workout entries

**State Properties**:
- `exerciseName: String` - Editable exercise name
- `sets: Int` - Editable sets count
- `reps: Int?` - Editable reps (optional)
- `weight: Double` - Editable weight
- `unit: String` - Editable unit ("kg" or "lb")
- `performedAt: Date` - Editable date
- `notes: String` - Editable notes
- `errorMessage: String?` - Validation errors
- `isLoading: Bool` - Loading state

**Key Methods**:

**Save/Delete**:
- ✅ `saveChanges()` - Persist modifications
  - Validates all fields
  - Updates entry properties
  - Saves ModelContext
  - Returns bool for success
  
- ✅ `deleteEntry()` - Remove entry
  - Deletes from context
  - Saves changes
  - Returns bool for success

**Validation**:
- Exercise name: not empty
- Sets: 1-99
- Reps: 1-999 (if provided)
- Weight: 0.1-9999
- Unit: "kg" or "lb"

**Utilities**:
- ✅ `reset()` - Revert to original values
  
- ✅ `toggleUnit()` - Convert between kg/lb
  - Converts weight automatically
  - 1 kg = 2.20462 lb
  - Rounds to 1 decimal place
  
- ✅ `hasUnsavedChanges()` - Detect modifications
  - Compares current state to original
  - Useful for confirmation dialogs
  
- ✅ `displaySummary()` - Formatted summary string
  
- ✅ `clearError()` - Clear error messages

**Architecture**:
- Uses `@Observable` macro
- Holds reference to original entry
- Non-destructive editing (reset available)

#### 5. Parser Fix (`Parsers/WorkoutParser.swift`)
**Bug Fixed**: "Bench press 3x5" was incorrectly parsing "5" as weight

**New Logic**:
1. **First priority**: Look for number with explicit unit (kg/lb/lbs)
   - If found, that's definitely the weight
2. **Second priority**: Look for standalone number AFTER AxB pattern
   - Must come after sets/reps info
   - Defaults to "kg"
3. **No match**: Throw `noWeightFound` error

**Test now passes**: ✅ "Bench press 3x5" → NoWeightFound error

### Architecture Decisions

#### Why @Observable?
- ✅ Modern Swift (iOS 17+)
- ✅ Simpler than ObservableObject
- ✅ No need for @Published
- ✅ Automatic change tracking
- ✅ Better performance

#### ViewModels as Classes
- ✅ Reference semantics for shared state
- ✅ Proper lifecycle management
- ✅ Dependency injection ready

#### SwiftData Integration
- ✅ Direct ModelContext usage
- ✅ Type-safe Predicates with #Predicate macro
- ✅ FetchDescriptor for queries
- ✅ Sorting and filtering built-in

#### Error Handling
- ✅ Error states exposed as optional strings
- ✅ Boolean return values for save/delete
- ✅ Clear error messages for UI

### Usage Examples

#### HomeViewModel
```swift
struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HomeViewModel?
    
    var body: some View {
        VStack {
            TextField("Enter workout", text: Binding(
                get: { viewModel?.inputText ?? "" },
                set: { viewModel?.inputText = $0 }
            ))
            
            Button("Add") {
                viewModel?.addEntry(fromText: viewModel?.inputText ?? "")
            }
            
            if let error = viewModel?.errorMessage {
                Text(error).foregroundColor(.red)
            }
        }
        .onAppear {
            viewModel = HomeViewModel(modelContext: modelContext)
        }
    }
}
```

#### ExerciseDetailViewModel
```swift
struct ExerciseDetailView: View {
    let exerciseName: String
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: ExerciseDetailViewModel?
    
    var body: some View {
        VStack {
            Text("PR: \(viewModel?.personalRecordDisplay() ?? "N/A")")
            Text(viewModel?.weightTrend() ?? "")
            
            List(viewModel?.entries ?? []) { entry in
                Text(entry.displaySummary)
            }
        }
        .onAppear {
            viewModel = ExerciseDetailViewModel(
                exerciseName: exerciseName,
                modelContext: modelContext
            )
        }
    }
}
```

#### EditEntryViewModel
```swift
struct EditEntryView: View {
    let entry: WorkoutEntry
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: EditEntryViewModel?
    
    var body: some View {
        Form {
            TextField("Exercise", text: Binding(
                get: { viewModel?.exerciseName ?? "" },
                set: { viewModel?.exerciseName = $0 }
            ))
            
            Stepper("Sets: \(viewModel?.sets ?? 0)", 
                    value: Binding(
                        get: { viewModel?.sets ?? 1 },
                        set: { viewModel?.sets = $0 }
                    ))
            
            Button("Save") {
                if viewModel?.saveChanges() == true {
                    dismiss()
                }
            }
            
            Button("Delete", role: .destructive) {
                if viewModel?.deleteEntry() == true {
                    dismiss()
                }
            }
        }
        .onAppear {
            viewModel = EditEntryViewModel(
                entry: entry,
                modelContext: modelContext
            )
        }
    }
}
```

### Testing ViewModels

ViewModels are easily testable:
```swift
func testAddEntry() throws {
    let context = PersistenceController.preview.container.mainContext
    let viewModel = HomeViewModel(modelContext: context)
    
    let success = viewModel.addEntry(fromText: "Bench press 3x5 120kg")
    
    XCTAssertTrue(success)
    XCTAssertNil(viewModel.errorMessage)
    XCTAssertEqual(viewModel.inputText, "") // Cleared on success
    
    let entries = viewModel.fetchRecentEntries(limit: 1)
    XCTAssertEqual(entries.count, 1)
    XCTAssertEqual(entries.first?.exerciseName, "Bench press")
}
```

### What's Ready

✅ **Complete separation**: Views → ViewModels → SwiftData  
✅ **CRUD operations**: Create, Read, Update, Delete  
✅ **Error handling**: User-friendly error messages  
✅ **Statistics**: PR, volume, trends, analytics  
✅ **Type-safe queries**: Using SwiftData Predicates  
✅ **Unit conversion**: kg ↔ lb with automatic calculation  
✅ **Change tracking**: Detect unsaved modifications  

### Next Steps (Future Milestones)

- **Milestone D**: Build Home screen UI
- **Milestone E**: Build Exercise Detail screen with charts
- **Milestone F**: Build Edit Entry screen

---

**Status**: ✅ Ready for approval and Milestone D
