import SwiftUI

struct ContentView: View {
    @State private var model: EditorModel = EditorModel()

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    LabeledEditorSection(title: "Goal") {
                        TextField("0", value: goalBinding, format: .number.precision(.fractionLength(0 ... 2)))
                            .textFieldStyle(.roundedBorder)
                    }

                    LabeledEditorSection(title: "Value Items") {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(model.state.sources) { source in
                                HStack(alignment: .center, spacing: 10) {
                                    TextField("Source", text: nameBinding(for: source.id))
                                        .textFieldStyle(.roundedBorder)

                                    TextField("0", value: amountBinding(for: source.id), format: .number.precision(.fractionLength(0 ... 2)))
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 112)

                                    ColorPicker("", selection: colorBinding(for: source.id), supportsOpacity: false)
                                        .labelsHidden()
                                        .frame(width: 32)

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
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }

                    LabeledEditorSection(title: "Goal Progress") {
                        VStack(alignment: .leading, spacing: 10) {
                            DateFieldRow(title: "Start", selection: startDateBinding, showsTodayButton: true) {
                                model.jumpStartDateToToday()
                            }

                            DateFieldRow(title: "End", selection: endDateBinding, showsTodayButton: false) { }
                        }
                    }

                    if let validationMessage: String = model.validationMessage {
                        Text(validationMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                .frame(width: 360, alignment: .leading)
                .padding(20)
            }
            .scrollIndicators(.hidden)
            .frame(width: 396)
            .frame(maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
            )

            WidgetCardView(snapshot: model.snapshot)
                .frame(width: 340, height: 132)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                )
                .padding(.top, 6)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .controlBackgroundColor))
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

private struct LabeledEditorSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            content()
        }
    }
}

private struct DateFieldRow: View {
    let title: String
    let selection: Binding<Date>
    let showsTodayButton: Bool
    let onTodayTap: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(title)
                .font(.subheadline)
                .frame(width: 36, alignment: .leading)

            DatePicker("", selection: selection, displayedComponents: .date)
                .labelsHidden()
                .datePickerStyle(FieldDatePickerStyle())
                .controlSize(.small)

            if showsTodayButton {
                Button("Today") {
                    onTodayTap()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
    }
}
