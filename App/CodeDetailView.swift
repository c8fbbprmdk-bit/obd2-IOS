import SwiftUI

struct CodeDetailView: View {
    let code: DiagnosticCode
    @EnvironmentObject private var library: CodeLibrary

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                likelyRepair
                drivingGuidance
                diagnosticSteps
                alternativeCauses
                LibraryFootnote()
                    .padding(.horizontal, 2)
            }
            .padding(22)
            .padding(.bottom, 20)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(CodeTheme.background)
        .navigationTitle("Code details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(CodeTheme.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: code.shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Share \(code.code) repair guidance")

                Button {
                    library.toggleSaved(code)
                } label: {
                    Image(systemName: library.isSaved(code) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityLabel(library.isSaved(code) ? "Remove \(code.code) from saved codes" : "Save \(code.code)")
            }
        }
        .onAppear { library.recordViewed(code) }
        .sensoryFeedback(.selection, trigger: library.savedCodes)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label(code.system.rawValue.uppercased(), systemImage: code.system.symbol)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(CodeTheme.muted)
                Spacer()
                Text("OBD-II")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(CodeTheme.muted)
            }

            Text(code.code)
                .font(.system(size: 52, weight: .semibold, design: .monospaced))
                .tracking(-2)
                .foregroundStyle(CodeTheme.accent)
                .accessibilityAddTraits(.isHeader)

            Text(code.title)
                .font(.title2.weight(.bold))
                .foregroundStyle(CodeTheme.text)
                .fixedSize(horizontal: false, vertical: true)

            UrgencyBadge(urgency: code.urgency)

            Text(code.summary)
                .font(.subheadline)
                .foregroundStyle(CodeTheme.muted)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var likelyRepair: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "wrench.and.screwdriver.fill")
                Text("LIKELY REPAIR PATH")
                    .tracking(1.5)
            }
            .font(.system(size: 11, weight: .bold, design: .monospaced))

            Text(code.likelyFix)
                .font(.title3.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)

            Text(code.explanation)
                .font(.subheadline)
                .foregroundStyle(CodeTheme.background.opacity(0.8))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: 7) {
                Image(systemName: "checkmark.magnifyingglass")
                Text("Test first. Replace only what is confirmed faulty.")
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.caption.weight(.semibold))
            .padding(.top, 4)
        }
        .foregroundStyle(CodeTheme.background)
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CodeTheme.accent, in: RoundedRectangle(cornerRadius: 24))
    }

    private var drivingGuidance: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("Can I keep driving?", systemImage: "exclamationmark.shield")
                    .font(.headline)
                    .foregroundStyle(CodeTheme.color(for: code.urgency))
                Text(code.drivingAdvice)
                    .font(.subheadline)
                    .lineSpacing(4)
                    .foregroundStyle(CodeTheme.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var diagnosticSteps: some View {
        VStack(alignment: .leading, spacing: 17) {
            SectionHeading(eyebrow: "Before buying parts", title: "Check in this order")

            VStack(spacing: 0) {
                ForEach(Array(code.checks.enumerated()), id: \.offset) { index, check in
                    HStack(alignment: .top, spacing: 14) {
                        Text(String(format: "%02d", index + 1))
                            .font(.system(.caption, design: .monospaced, weight: .bold))
                            .foregroundStyle(CodeTheme.accent)
                            .frame(width: 32, height: 32)
                            .background(CodeTheme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                        Text(check)
                            .font(.subheadline)
                            .lineSpacing(4)
                            .foregroundStyle(CodeTheme.text)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.vertical, 17)
                    .accessibilityElement(children: .combine)

                    if index < code.checks.count - 1 {
                        Rectangle()
                            .fill(CodeTheme.border)
                            .frame(height: 1)
                            .padding(.leading, 46)
                    }
                }
            }
            .padding(.horizontal, 18)
            .background(CodeTheme.surface, in: RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(CodeTheme.border))
        }
    }

    private var alternativeCauses: some View {
        VStack(alignment: .leading, spacing: 17) {
            SectionHeading(eyebrow: "Keep an open mind", title: "Other possible causes")
            SurfaceCard {
                VStack(alignment: .leading, spacing: 15) {
                    ForEach(code.otherCauses, id: \.self) { cause in
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(CodeTheme.muted)
                                .frame(width: 5, height: 5)
                                .padding(.top, 7)
                            Text(cause)
                                .font(.subheadline)
                                .foregroundStyle(CodeTheme.text)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }
}
