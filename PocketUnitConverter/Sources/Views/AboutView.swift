import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    private let repoURL = URL(string: "https://github.com/mitchleung/pocket-unit-converter")!

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Image("LaunchLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 140, height: 140)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        .shadow(radius: 6, y: 3)
                        .padding(.top, 12)

                    VStack(spacing: 6) {
                        Text("Pocket Unit Converter")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(.white)
                        Text("Version \(Bundle.main.appVersionString)")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.silverTick.opacity(0.75))
                    }

                    Text("Pocket Unit Converter is a simple offline unit converter for everyday measurements. Convert length, weight/mass, volume, temperature, and area quickly on your Apple devices.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AppTheme.silverTick.opacity(0.85))
                        .padding(.horizontal)

                    Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                        GridRow {
                            Image(systemName: "wifi.slash")
                                .frame(width: 22)
                            Text("Offline and on-device")
                        }
                        GridRow {
                            Image(systemName: "ruler")
                                .frame(width: 22)
                            Text("Length, Weight/Mass, Volume, Temperature, Area")
                        }
                        GridRow {
                            Image(systemName: "apple.logo")
                                .frame(width: 22)
                            Text("iOS, iPadOS, macOS, watchOS")
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppTheme.cardBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(AppTheme.silverTick.opacity(0.12), lineWidth: 1)
                            )
                    )

                    Link(destination: repoURL) {
                        Label("GitHub Repository", systemImage: "link")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.brassGold)
                    .foregroundStyle(AppTheme.navyDeep)

                    Text("https://github.com/mitchleung/pocket-unit-converter")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.silverTick.opacity(0.65))
                        #if !os(watchOS)
                        .textSelection(.enabled)
                        #endif
                }
                .padding(24)
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .background {
                AppTheme.background
                    .ignoresSafeArea()
            }
            .navigationTitle("About")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(macOS)
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .semibold))
                            .frame(width: 20, height: 20)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Close")
                    .help("Close")
                }
                #elseif os(iOS)
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .tint(AppTheme.brassGold)
                    .accessibilityLabel("Close")
                }
                #endif
            }
        }
        .preferredColorScheme(.dark)
        .tint(AppTheme.brassGold)
    }
}

private extension Bundle {
    var appVersionString: String {
        let version = object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        let build = object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    AboutView()
}
