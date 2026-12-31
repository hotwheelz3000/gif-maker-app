import SwiftUI

/// Black and grey look with rounded buttons and one gradient. Colors keep white text at 4.5:1 contrast or better.
enum Theme {
    static let purple = Color(red: 0.42, green: 0.24, blue: 0.94)
    static let pink = Color(red: 0.76, green: 0.11, blue: 0.45)
    static let blue = Color(red: 0.0, green: 0.62, blue: 1.0)
    static let green = Color(red: 0.0, green: 0.86, blue: 0.52)
    static let yellow = Color(red: 1.0, green: 0.85, blue: 0.2)

    static let background = Color.black
    /// Buttons, cards and the outline of the bottom tool bar.
    static let surface = Color(white: 0.14)
    /// The bottom tool bar and its selected tool.
    static let bar = Color.black
    static let barSelected = surface
    static let secondaryText = Color(white: 0.7)
    /// The trim handles, time bubble and centering guides, with what's drawn on them.
    static let trim = Color.yellow
    static let onTrim = Color.black

    static let gradient = LinearGradient(colors: [purple, pink], startPoint: .leading, endPoint: .trailing)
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
    /// The app's button and card surface: gradient when prominent, dark grey otherwise.
    func raised(prominent: Bool = false, radius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return self
            .background(prominent ? AnyShapeStyle(Theme.gradient) : AnyShapeStyle(Theme.surface), in: shape)
            .overlay {
                if prominent { shape.strokeBorder(Theme.highlight, lineWidth: 1) }
            }
    }
}

/// Big button: gradient when prominent, dark grey otherwise.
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

/// Small dark rounded button for icons and short words; at least 44 × 44 points.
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
