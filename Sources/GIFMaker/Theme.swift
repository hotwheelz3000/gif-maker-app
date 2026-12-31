import SwiftUI

/// Violet-black look with outlined buttons and one gradient. Colors keep white text at 4.5:1 contrast or better.
enum Theme {
    static let purple = Color(red: 0.42, green: 0.24, blue: 0.94)
    static let pink = Color(red: 0.76, green: 0.11, blue: 0.45)
    static let blue = Color(red: 0.0, green: 0.62, blue: 1.0)
    static let green = Color(red: 0.0, green: 0.86, blue: 0.52)
    static let yellow = Color(red: 1.0, green: 0.85, blue: 0.2)

    static let background = Color(red: 0.055, green: 0.043, blue: 0.086)
    /// Buttons and cards, with `edge` as their thin outline.
    static let surface = Color(red: 0.13, green: 0.11, blue: 0.184)
    static let edge = Color(red: 0.208, green: 0.18, blue: 0.286)
    /// The bottom tool bar and its selected tool.
    static let bar = Color(red: 0.102, green: 0.086, blue: 0.149)
    static let barSelected = Color(red: 0.184, green: 0.157, blue: 0.263)
    static let secondaryText = Color(red: 0.725, green: 0.70, blue: 0.79)
    /// Icons drawn on yellow (the trim handles) and text in the time bubble.
    static let onYellow = Color(red: 0.10, green: 0.08, blue: 0.0)

    static let gradient = LinearGradient(colors: [purple, pink], startPoint: .leading, endPoint: .trailing)
    /// Lighter gradient for the selected tool's icon.
    static let iconGradient = LinearGradient(
        colors: [Color(red: 0.65, green: 0.545, blue: 1.0), Color(red: 1.0, green: 0.435, blue: 0.69)],
        startPoint: .leading, endPoint: .trailing
    )
    /// Soft light along the top edge of gradient buttons.
    static let highlight = LinearGradient(
        colors: [.white.opacity(0.28), .white.opacity(0)], startPoint: .top, endPoint: .center
    )
    /// Used for the Home screen icon.
    static let rainbow = LinearGradient(
        colors: [green, blue, purple, pink, yellow], startPoint: .leading, endPoint: .trailing
    )
}

extension View {
    /// The app's button and card surface: gradient when prominent, outlined violet otherwise.
    func raised(prominent: Bool = false, radius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return self
            .background(prominent ? AnyShapeStyle(Theme.gradient) : AnyShapeStyle(Theme.surface), in: shape)
            .overlay {
                shape.strokeBorder(
                    prominent ? AnyShapeStyle(Theme.highlight) : AnyShapeStyle(Theme.edge), lineWidth: 1
                )
            }
    }
}

/// Big button: gradient when prominent, outlined violet otherwise.
struct PillButtonStyle: ButtonStyle {
    var prominent = true

    func makeBody(configuration: Configuration) -> some View {
        PillBody(configuration: configuration, prominent: prominent)
    }

    private struct PillBody: View {
        let configuration: ButtonStyle.Configuration
        let prominent: Bool
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 22)
                .frame(minHeight: 60)
                .raised(prominent: prominent, radius: 20)
                .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
                .contentShape(Rectangle())
        }
    }
}

/// Small outlined rounded button for icons and short words; at least 44 × 44 points.
struct ChipButtonStyle: ButtonStyle {
    var selected = false

    func makeBody(configuration: Configuration) -> some View {
        ChipBody(configuration: configuration, selected: selected)
    }

    private struct ChipBody: View {
        let configuration: ButtonStyle.Configuration
        let selected: Bool
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
                // Labels stay on one line and shrink to fit (e.g. "Boomerang", "24 fps").
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 10)
                .frame(minWidth: 48, minHeight: 46)
                .raised(prominent: selected, radius: 16)
                .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.35)
                .contentShape(Rectangle())
        }
    }
}

/// A row of chips where one is selected (replaces the small segmented controls).
struct ChipPicker<Value: Hashable>: View {
    let title: String
    let options: [(value: Value, label: String)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 8) {
            ForEach(options.indices, id: \.self) { i in
                let option = options[i]
                Button {
                    selection = option.value
                } label: {
                    Text(option.label)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChipButtonStyle(selected: selection == option.value))
                .accessibilityLabel("\(title) \(option.label)")
                .accessibilityAddTraits(selection == option.value ? .isSelected : [])
            }
        }
    }
}

/// Replaces the system back button so the swipe-back gesture is off on this screen.
struct NoSwipeBack: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Back")
                }
            }
    }
}

extension View {
    func noSwipeBack() -> some View { modifier(NoSwipeBack()) }
}
