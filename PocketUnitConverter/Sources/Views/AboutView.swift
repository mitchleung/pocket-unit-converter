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
                        Text("Version \(Bundle.main.appVersionString)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Text("Pocket Unit Converter is a simple offline unit converter for everyday measurements. Convert length, weight/mass, volume, temperature, and area quickly on your Apple devices.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 10) {
                        Label("Offline and on-device", systemImage: "wifi.slash")
                        Label("Length, Weight/Mass, Volume, Temperature, Area", systemImage: "ruler")
                        Label("iOS, iPadOS, macOS, watchOS", systemImage: "apple.logo")
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.primary.opacity(0.05))
                    )

                    Link(destination: repoURL) {
                        Label("GitHub Repository", systemImage: "link")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Text("https://github.com/mitchleung/pocket-unit-converter")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        #if !os(watchOS)
                        .textSelection(.enabled)
                        #endif
                }
                .padding(24)
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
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
                    }
                    .accessibilityLabel("Close")
                }
                #else
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close")
                }
                #endif
            }
        }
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
