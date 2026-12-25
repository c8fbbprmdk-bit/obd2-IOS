import SwiftUI

enum CodeTheme {
    static let background = Color(red: 0.045, green: 0.067, blue: 0.067)
    static let surface = Color(red: 0.085, green: 0.116, blue: 0.112)
    static let elevated = Color(red: 0.12, green: 0.16, blue: 0.15)
    static let accent = Color(red: 0.79, green: 0.96, blue: 0.47)
    static let text = Color(red: 0.94, green: 0.96, blue: 0.92)
    static let muted = Color(red: 0.61, green: 0.68, blue: 0.64)
    static let border = Color.white.opacity(0.08)

    static func color(for urgency: CodeUrgency) -> Color {
        switch urgency {
        case .soon: return Color(red: 0.75, green: 0.83, blue: 0.66)
        case .prompt: return Color(red: 1, green: 0.76, blue: 0.38)
        case .urgent: return Color(red: 1, green: 0.48, blue: 0.45)
        }
    }
}

struct SurfaceCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(CodeTheme.surface, in: RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(CodeTheme.border))
    }
}

struct SectionHeading: View {
    let eyebrow: String
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(eyebrow.uppercased())
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .tracking(2)
                .foregroundStyle(CodeTheme.muted)
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(CodeTheme.text)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

struct UrgencyBadge: View {
    let urgency: CodeUrgency

    var body: some View {
        Label(urgency.rawValue, systemImage: urgency == .urgent ? "exclamationmark.triangle.fill" : "circle.fill")
            .font(.caption.weight(.semibold))
            .foregroundStyle(CodeTheme.color(for: urgency))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(CodeTheme.color(for: urgency).opacity(0.10), in: Capsule())
    }
}

struct CodeRow: View {
    let code: DiagnosticCode

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: code.system.symbol)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(CodeTheme.accent)
                .frame(width: 46, height: 46)
                .background(CodeTheme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 5) {
                Text(code.code)
                    .font(.system(.headline, design: .monospaced))
                    .foregroundStyle(CodeTheme.text)
                Text(code.title)
                    .font(.subheadline)
                    .foregroundStyle(CodeTheme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(CodeTheme.muted)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CodeTheme.surface, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(CodeTheme.border))
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}

struct LibraryFootnote: View {
    var body: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: "info.circle")
                .padding(.top, 2)
            Text("A code is a clue, not a diagnosis. Confirm the cause for your exact vehicle before replacing parts.")
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.caption)
        .foregroundStyle(CodeTheme.muted)
        .lineSpacing(3)
    }
}

struct LibraryEmptyState: View {
    let symbol: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(CodeTheme.accent)
                .frame(width: 76, height: 76)
                .background(CodeTheme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 24))
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(CodeTheme.text)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(CodeTheme.muted)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 22)
        .padding(.vertical, 36)
    }
}
