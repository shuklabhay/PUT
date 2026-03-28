import SwiftUI

struct ContentView: View {
    @State private var model: EditorModel = EditorModel()

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Goal")
                            .font(.headline)

                        TextField("0", value: goalBinding, format: .number.precision(.fractionLength(0 ... 2)))
                            .textFieldStyle(.roundedBorder)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Value Items")
                            .font(.headline)

                        ForEach(model.state.sources) { source in
                            HStack(alignment: .center, spacing: 12) {
                                TextField("Source", text: nameBinding(for: source.id))
                                    .textFieldStyle(.roundedBorder)

                                TextField("0", value: amountBinding(for: source.id), format: .number.precision(.fractionLength(0 ... 2)))
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 120)

                                ColorPicker("", selection: colorBinding(for: source.id), supportsOpacity: false)
                                    .labelsHidden()
                                    .frame(width: 36)

                                Button {
                                    model.removeSource(id: source.id)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                            }
                        }

                        Button("Add Value Item") {
                            model.addSource()
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Time Progress")
                            .font(.headline)

                        DatePicker("Start", selection: startDateBinding, displayedComponents: .date)
                        DatePicker("End", selection: endDateBinding, displayedComponents: .date)
                    }

                    if let validationMessage: String = model.validationMessage {
                        Text(validationMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(nsColor: .windowBackgroundColor))

            WidgetCardView(snapshot: model.snapshot)
                .frame(width: 380, height: 140)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 10)
                .padding(.top, 24)
                .padding(.trailing, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var goalBinding: Binding<Double> {
        Binding<Double>(
            get: {
                model.state.netWorthGoal
            },
            set: { value in
                model.updateGoal(value)
            }
        )
    }

    private var startDateBinding: Binding<Date> {
        Binding<Date>(
            get: {
                model.state.customRangeStart
            },
            set: { date in
                model.updateStartDate(date)
            }
        )
    }

    private var endDateBinding: Binding<Date> {
        Binding<Date>(
            get: {
                model.state.customRangeEnd
            },
            set: { date in
                model.updateEndDate(date)
            }
        )
    }

    private func nameBinding(for sourceID: UUID) -> Binding<String> {
        Binding<String>(
            get: {
                model.state.sources.first(where: { source in
                    source.id == sourceID
                })?.name ?? ""
            },
            set: { value in
                model.updateSourceName(id: sourceID, name: value)
            }
        )
    }

    private func amountBinding(for sourceID: UUID) -> Binding<Double> {
        Binding<Double>(
            get: {
                model.state.sources.first(where: { source in
                    source.id == sourceID
                })?.amount ?? 0
            },
            set: { value in
                model.updateSourceAmount(id: sourceID, amount: value)
            }
        )
    }

    private func colorBinding(for sourceID: UUID) -> Binding<Color> {
        Binding<Color>(
            get: {
                Color(hex: model.state.sources.first(where: { source in
                    source.id == sourceID
                })?.colorHex ?? "000000")
            },
            set: { color in
                model.updateSourceColor(id: sourceID, color: color)
            }
        )
    }
}
