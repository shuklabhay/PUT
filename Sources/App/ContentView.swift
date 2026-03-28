import AppKit
import SwiftUI

struct ContentView: View {
    @State private var model: EditorModel = EditorModel()

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    LabeledEditorSection(title: "Goal") {
                        LiveNumberField("0", value: goalBinding)
                    }

                    LabeledEditorSection(title: "Value Items") {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(model.state.sources) { source in
                                HStack(alignment: .center, spacing: 10) {
                                    TextField("Source", text: nameBinding(for: source.id))
                                        .textFieldStyle(.plain)
                                        .modifier(EditorFieldModifier())

                                    LiveNumberField("0", value: amountBinding(for: source.id))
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
                            .buttonStyle(SecondaryButtonStyle())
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
            .frame(width: 396, alignment: .topLeading)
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
        .padding(20)
        .background(Color(hex: "F4F5F7"))
        .task {
            SharedStore.shared.reloadWidgetTimelines()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            model.reloadFromStore()
            SharedStore.shared.reloadWidgetTimelines()
        }
        .onReceive(DistributedNotificationCenter.default().publisher(for: Notification.Name(SharedConstants.dashboardDidChangeNotificationName))) { _ in
            model.reloadFromStore()
        }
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

private struct LiveNumberField: View {
    let placeholder: String
    let value: Binding<Double>

    @FocusState private var isFocused: Bool
    @State private var text: String

    init(_ placeholder: String, value: Binding<Double>) {
        self.placeholder = placeholder
        self.value = value
        _text = State(initialValue: Self.formattedText(for: value.wrappedValue))
    }

    var body: some View {
        TextField(placeholder, text: $text)
            .textFieldStyle(.plain)
            .modifier(EditorFieldModifier())
            .focused($isFocused)
            .onChange(of: text) { _, nextText in
                if let parsedValue: Double = Self.parsedValue(from: nextText) {
                    value.wrappedValue = parsedValue
                } else if nextText.isEmpty {
                    value.wrappedValue = 0
                }
            }
            .onChange(of: value.wrappedValue, initial: true) { _, nextValue in
                let formattedText: String = Self.formattedText(for: nextValue)
                if !isFocused, text != formattedText {
                    text = formattedText
                }
            }
            .onChange(of: isFocused) { _, nextIsFocused in
                if !nextIsFocused {
                    text = Self.formattedText(for: value.wrappedValue)
                }
            }
    }

    private static func formattedText(for value: Double) -> String {
        let formatter: NumberFormatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "0"
    }

    private static func parsedValue(from text: String) -> Double? {
        let sanitizedText: String = text
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return Double(sanitizedText)
    }
}

private struct LabeledEditorSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.black.opacity(0.78))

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
                .controlSize(.regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.black.opacity(0.04))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                )

            if showsTodayButton {
                Button("Today") {
                    onTodayTap()
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
    }
}

private struct EditorFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Color.black.opacity(0.82))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.black.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
            )
    }
}

private struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Color.black.opacity(configuration.isPressed ? 0.6 : 0.78))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.black.opacity(configuration.isPressed ? 0.08 : 0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
            )
    }
}
