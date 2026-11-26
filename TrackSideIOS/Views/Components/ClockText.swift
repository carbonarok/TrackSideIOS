import SwiftUI

/// A time or short code as the board shows it: bold, with even-width
/// digits so columns line up. When the value changes, the digits roll to
/// the new one, a single cheap text transition rather than a view per
/// character, so long boards scroll smoothly.
struct ClockText: View {
    let text: String
    var style: Font.TextStyle = .body
    var weight: Font.Weight = .semibold
    var design: Font.Design = .default
    var color: Color = .primary

    var body: some View {
        Text(text)
            .font(.system(style, design: design).weight(weight))
            .monospacedDigit()
            .foregroundStyle(color)
            .lineLimit(1)
            .fixedSize()
            .contentTransition(.numericText())
            .animation(.snappy, value: text)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 12) {
        ClockText(text: "12:42", style: .title2, weight: .bold)
        ClockText(text: "12:47", color: .delayMinor)
        ClockText(text: "2W00", style: .caption)
    }
    .padding()
}
