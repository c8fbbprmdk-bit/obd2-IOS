import SwiftUI

struct GuideView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("A little knowledge.\nA better next step.")
                            .font(.system(.largeTitle, design: .rounded, weight: .bold))
                            .foregroundStyle(CodeTheme.text)
                        Text("Understand what your car is telling you—without guessing which part to buy.")
                            .font(.subheadline)
                            .lineSpacing(4)
                            .foregroundStyle(CodeTheme.muted)
                    }

                    SurfaceCard {
                        VStack(alignment: .leading, spacing: 13) {
                            Label("Flashing light? Stop safely.", systemImage: "exclamationmark.triangle.fill")
                                .font(.headline)
                                .foregroundStyle(CodeTheme.color(for: .prompt))
                            Text("A flashing check-engine light can signal a misfire that damages the catalytic converter. Pull over safely and switch off if the light flashes or the engine shakes strongly. Oil-pressure warnings, overheating, visible fuel or strong fuel odor also require immediate attention.")
                                .font(.subheadline)
                                .foregroundStyle(CodeTheme.text)
                                .lineSpacing(4)
                        }
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeading(eyebrow: "Start here", title: "From warning light to a plan")
                        guideStep(number: "01", title: "Read the code", text: "Use a compatible OBD-II scanner at your vehicle's diagnostic port, usually below the dashboard. Follow its instructions. Codewise is a reference library; it does not connect to your vehicle or read live data.")
                        guideStep(number: "02", title: "Save the full picture", text: "Write down every code, whether it is pending or confirmed, and any freeze-frame data. Note when the symptoms happen. Search by code here, or try a term such as misfire or coolant.")
                        guideStep(number: "03", title: "Verify before replacing", text: "Use the likely repair path as a starting point. Follow the checks and consult service information for your year, make, model and engine. A code describes a detected condition, not necessarily a failed part.")
                    }

                    codeAnatomy

                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeading(eyebrow: "Good to know", title: "Common questions")
                        question("Should I clear the code first?", answer: "No—save the codes and freeze-frame data first. Clearing a code does not repair the problem and can reset emissions readiness monitors. Permanent codes generally clear only after the vehicle confirms a successful repair through its own tests.")
                        question("What do bank and sensor numbers mean?", answer: "Bank 1 is the side of the engine containing cylinder 1; bank 2 is the other bank, if present. In the oxygen-sensor entries here, sensor 1 is upstream of the converter and sensor 2 is downstream. Check the exact layout in your vehicle's service information.")
                        question("Why isn't my code listed?", answer: "This offline edition covers \(CodeCatalog.all.count) common generic powertrain codes, not every OBD-II or manufacturer-specific code. Body, chassis, network and unsupported powertrain codes need the appropriate manufacturer reference. We do not guess a diagnosis for missing codes.")
                        question("How certain is the likely fix?", answer: "These are general repair paths, not vehicle-specific diagnoses or measured probability rankings. The most likely cause changes with your engine, symptoms, other codes and test results. A qualified technician can confirm the fault.")
                    }

                    Label("Offline by design. No account required.", systemImage: "wifi.slash")
                        .font(.caption)
                        .foregroundStyle(CodeTheme.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .padding(22)
                .padding(.bottom, 20)
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .background(CodeTheme.background)
            .navigationTitle("Field guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CodeTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private var codeAnatomy: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeading(eyebrow: "Decode the code", title: "Five characters. One clue.")
                HStack(spacing: 8) {
                    ForEach(Array("P0420".enumerated()), id: \.offset) { index, character in
                        Text(String(character))
                            .font(.system(.title, design: .monospaced, weight: .semibold))
                            .foregroundStyle(index == 0 ? CodeTheme.background : CodeTheme.text)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(index == 0 ? CodeTheme.accent : CodeTheme.elevated, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .accessibilityLabel("Example code: P zero four two zero")
                Text("The first letter tells you which vehicle system reported the fault.")
                    .font(.subheadline)
                    .foregroundStyle(CodeTheme.muted)
                    .lineSpacing(3)
                VStack(spacing: 12) {
                    systemKey("P", title: "Powertrain", description: "Engine & transmission")
                    systemKey("B", title: "Body", description: "Cabin & body systems")
                    systemKey("C", title: "Chassis", description: "Chassis systems")
                    systemKey("U", title: "Network", description: "Module communication")
                }
                Text("The remaining characters identify the fault. Some definitions are manufacturer-specific—always verify the exact vehicle's information.")
                    .font(.caption)
                    .foregroundStyle(CodeTheme.muted)
                    .lineSpacing(3)
            }
        }
    }

    private func guideStep(number: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 15) {
            Text(number)
                .font(.system(.caption, design: .monospaced, weight: .bold))
                .foregroundStyle(CodeTheme.accent)
                .padding(.top, 4)
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(CodeTheme.text)
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(CodeTheme.muted)
                    .lineSpacing(4)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    private func question(_ title: String, answer: String) -> some View {
        SurfaceCard {
            DisclosureGroup {
                Text(answer)
                    .font(.subheadline)
                    .foregroundStyle(CodeTheme.muted)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)
            } label: {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(CodeTheme.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func systemKey(_ letter: String, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(letter)
                .font(.system(.caption, design: .monospaced, weight: .bold))
                .foregroundStyle(CodeTheme.accent)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).foregroundStyle(CodeTheme.text)
                Text(description).foregroundStyle(CodeTheme.muted)
            }
            .font(.caption)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}

struct LibraryInfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(CodeTheme.background)
                        .frame(width: 64, height: 64)
                        .background(CodeTheme.accent, in: RoundedRectangle(cornerRadius: 20))
                    Text("Clarity, not guesswork.")
                        .font(.title.weight(.bold))
                        .foregroundStyle(CodeTheme.text)
                    Text("Codewise helps you understand common OBD-II codes and the checks that lead to a repair. Everything in this edition works offline.")
                        .foregroundStyle(CodeTheme.muted)
                        .lineSpacing(4)
                    SurfaceCard {
                        VStack(alignment: .leading, spacing: 18) {
                            Label("\(CodeCatalog.all.count) common powertrain codes", systemImage: "square.stack.3d.up")
                            Label("Likely repair paths, not guaranteed fixes", systemImage: "checkmark.magnifyingglass")
                            Label("Saved codes stay on this device", systemImage: "bookmark")
                            Label("No scanner connection or live diagnosis", systemImage: "info.circle")
                        }
                        .font(.subheadline)
                        .foregroundStyle(CodeTheme.text)
                    }
                    LibraryFootnote()
                }
                .padding(24)
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .background(CodeTheme.background)
            .navigationTitle("About Codewise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .tint(CodeTheme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
