import SwiftUI

struct WidgetCardView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            LabeledBar(title: "Value") {
                SegmentedThinBar(segments: snapshot.valueSegments)
            }

            LabeledBar(title: "Year Progress") {
                ProgressThinBar(progress: snapshot.yearProgress, fillColor: Color.black.opacity(0.9))
            }

            LabeledBar(title: "Time Progress") {
                ProgressThinBar(progress: snapshot.timeProgress, fillColor: Color.black.opacity(0.75))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.white)
    }
}

private struct LabeledBar<Bar: View>: View {
    let title: String
    @ViewBuilder let bar: () -> Bar

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.black.opacity(0.8))
                .frame(maxWidth: .infinity, alignment: .leading)

            bar()
                .frame(height: 7)
        }
    }
}

private struct ProgressThinBar: View {
    let progress: Double
    let fillColor: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3.5)
                    .fill(Color.black.opacity(0.1))

                RoundedRectangle(cornerRadius: 3.5)
                    .fill(fillColor)
                    .frame(width: proxy.size.width * progress)
            }
        }
    }
}

private struct SegmentedThinBar: View {
    let segments: [WidgetSegment]

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3.5)
                    .fill(Color.black.opacity(0.1))

                HStack(spacing: 0) {
                    ForEach(segments) { segment in
                        Color(hex: segment.colorHex)
                            .frame(width: proxy.size.width * segment.fraction)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .clipShape(RoundedRectangle(cornerRadius: 3.5))
            }
        }
    }
}
