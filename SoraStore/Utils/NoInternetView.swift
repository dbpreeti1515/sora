import SwiftUI
import Network

// MARK: - NoInternetView
public struct NoInternetView: View {
    public var title: String
    public var message: String
    public var retryTitle: String
    public var onRetry: (() async -> Void)?

    @State private var animatePulse: Bool = false
    @State private var rotate: Bool = false
    @State private var showHint: Bool = false
    @State private var isRetrying: Bool = false

    public init(
        title: String = "No Internet",
        message: String = "You're offline. Please check your connection and try again.",
        retryTitle: String = "Try Again",
        onRetry: (() async -> Void)? = nil
    ) {
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    public var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(.systemBackground), Color(.secondarySystemBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    // Concentric waves
                    ForEach(0..<3) { i in
                        Circle()
                            .strokeBorder(.secondary.opacity(0.25 - Double(i) * 0.06), lineWidth: 2)
                            .frame(width: 220 + CGFloat(i) * 40, height: 220 + CGFloat(i) * 40)
                            .scaleEffect(animatePulse ? 1.04 : 0.96)
                            .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true).delay(Double(i) * 0.12), value: animatePulse)
                    }

                    // Rotating dashed ring
                    Circle()
                        .trim(from: 0.0, to: 0.75)
                        .stroke(style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 10], dashPhase: 0))
                        .foregroundStyle(.tertiary)
                        .frame(width: 200, height: 200)
                        .rotationEffect(.degrees(rotate ? 360 : 0))
                        .animation(.linear(duration: 5.0).repeatForever(autoreverses: false), value: rotate)

                    // Central icon badge
                    ZStack {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .stroke(.quaternary, lineWidth: 1)
                            )
                            .frame(width: 140, height: 140)

                        Image(systemName: "wifi.slash")
                            .font(.system(size: 54, weight: .semibold))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.primary)
                            .accessibilityHidden(true)
                    }
                }
                .padding(.bottom, 6)

                // Title & Message
                VStack(spacing: 8) {
                    Text(Bundle.localizedString(forKey: title))
                        .font(.title2.weight(.semibold))
                        .multilineTextAlignment(.center)

                    Text(Bundle.localizedString(forKey: message))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .onAppear {
                            withAnimation(.easeInOut(duration: 0.6).delay(0.2)) { showHint = true }
                        }
                        .opacity(showHint ? 1 : 0)
                }

                // Retry button
                Button {
                    guard !isRetrying else { return }
                    Task {
                        isRetrying = true
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        if let onRetry {
                            await onRetry()
                        }
                        try? await Task.sleep(nanoseconds: 350_000_000)
                        isRetrying = false
                    }
                } label: {
                    HStack(spacing: 10) {
                        if isRetrying {
                            ProgressView().tint(.primary)
                        } else {
                            Image(systemName: "arrow.clockwise")
                                .imageScale(.medium)
                        }
                        Text(isRetrying ? Bundle.localizedString(forKey: "Checking…")  : Bundle.localizedString(forKey: retryTitle) )
                            .font(.headline)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        Capsule(style: .continuous)
                            .fill(.thinMaterial)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(.quaternary, lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Retry network request")
                .padding(.top, 6)

                // Tips row
                HStack(spacing: 14) {
                    Label("Wi‑Fi", systemImage: "wifi")
                    Label("Mobile Data", systemImage: "antenna.radiowaves.left.and.right")
                    Label("Airplane Mode", systemImage: "airplane")
                }
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.top, 8)
            }
            .padding(24)
        }
        .onAppear {
            animatePulse = true
            rotate = true
        }
    }
}

// MARK: - NoInternetOverlay Modifier
public struct NoInternetOverlay: ViewModifier {
    @ObservedObject private var monitor = NetworkMonitor.shared

    private var title: String
    private var message: String
    private var retryTitle: String
    private var onRetry: (() async -> Void)?

    public init(
        title: String = "No Internet",
        message: String = "You're offline. Please check your connection and try again.",
        retryTitle: String = "Try Again",
        onRetry: (() async -> Void)? = nil
    ) {
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    public func body(content: Content) -> some View {
        ZStack {
            content
            if !monitor.isConnected {
                NoInternetView(title: title, message: message, retryTitle: retryTitle, onRetry: onRetry)
                    .transition(.opacity.combined(with: .scale))
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: monitor.isConnected)
    }
}

public extension View {
    /// Present an overlay automatically when the device is offline.
    func noInternetOverlay(
        title: String = "noInternet",
        message: String = "msgnoInternet",
        retryTitle: String = "tryAgain",
        onRetry: (() async -> Void)? = nil
    ) -> some View {
        self.modifier(NoInternetOverlay(title: title, message: message, retryTitle: retryTitle, onRetry: onRetry))
    }
}

// MARK: - Preview
struct NoInternetView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NoInternetView(onRetry: {})
                .preferredColorScheme(.light)
            NoInternetView(title: "You're Offline", message: "We couldn't reach our servers. Connect to the internet and try again.")
                .preferredColorScheme(.dark)
        }
    }
}
