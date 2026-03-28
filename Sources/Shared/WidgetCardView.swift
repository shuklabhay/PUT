import SwiftUI

struct WidgetCardView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        ZStack {
            Color.white

            VStack(spacing: 0) {
                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 14) {
                    LabeledBar(title: "Value") {
                        SegmentedThinBar(segments: snapshot.valueSegments)
                    }

                    LabeledBar(title: "Year Progress") {
                        ProgressThinBar(progress: snapshot.yearProgress, fillColor: Color(hex: "1F2937"))
                    }

                    LabeledBar(title: "Goal Progress") {
                        ProgressThinBar(progress: snapshot.timeProgress, fillColor: Color(hex: "0F8B8D"))
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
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
                .lineLimit(1)
                .unredacted()

            bar()
                .frame(height: 6)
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
