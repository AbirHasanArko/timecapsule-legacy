import SwiftUI
import UIKit

/// Editorial "About TimeCapsule" sheet presenting app details and developer information
/// in strict alignment with TimeCapsule's design tokens and tactile interaction standards.
public struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @State private var didAppear: Bool = false
    @State private var copiedEmail: Bool = false
    
    private let developerName = "Abir Hasan Arko"
    private let developerEmail = "abirhasanarko2004@gmail.com"
    private let developerGitHubURL = URL(string: "https://github.com/AbirHasanArko")!
    private let developerGitHubHandle = "github.com/AbirHasanArko"
    
    public init() {}
    
    private var appVersionLabel: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "v\(version) · Build \(build)"
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // App Identity Hero
                    heroSection
                        .staggeredReveal(visible: didAppear, delay: 0.0, reduceMotion: reduceMotion)
                    
                    // About the App Card
                    aboutAppCard
                        .staggeredReveal(visible: didAppear, delay: 0.045, reduceMotion: reduceMotion)
                    
                    // Developer Card
                    developerCard
                        .staggeredReveal(visible: didAppear, delay: 0.09, reduceMotion: reduceMotion)
                    
                    // Footer Colophon
                    Text("Crafted with care for future memories.")
                        .font(Theme.Typography.serifQuote)
                        .foregroundColor(.secondary.opacity(0.8))
                        .padding(.top, 4)
                        .padding(.bottom, 32)
                        .staggeredReveal(visible: didAppear, delay: 0.135, reduceMotion: reduceMotion)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
            }
            .background(Theme.Colors.adaptiveBackground.ignoresSafeArea())
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        HapticFeedback.shared.light()
                        dismiss()
                    }
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.Colors.terracotta)
                }
            }
            .onAppear {
                didAppear = true
            }
        }
    }
    
    // MARK: - Hero Section
    private var heroSection: some View {
        VStack(spacing: 14) {
            // App Emblem Squircle
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.13, green: 0.11, blue: 0.10),
                                Color(red: 0.08, green: 0.07, blue: 0.07)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 88, height: 88)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(Theme.Colors.antiqueGold.opacity(0.28), lineWidth: 1)
                    )
                    .shadow(color: Theme.Colors.waxCrimson.opacity(0.22), radius: 16, x: 0, y: 8)
                
                Circle()
                    .fill(Theme.Colors.waxCrimson)
                    .frame(width: 56, height: 56)
                    .shadow(color: Color.black.opacity(0.35), radius: 6, x: 0, y: 3)
                
                Image(systemName: "hourglass")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(Theme.Colors.antiqueGold)
            }
            
            VStack(spacing: 6) {
                Text("TimeCapsule")
                    .font(Theme.Typography.serifLargeTitle)
                    .foregroundColor(.primary)
                
                Text("Lock your thoughts today.\nUnlock your memories tomorrow.")
                    .font(Theme.Typography.serifQuote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }
            
            Text(appVersionLabel)
                .font(Theme.Typography.countdownBadge)
                .foregroundColor(Theme.Colors.terracotta)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(
                    SwiftUI.Capsule()
                        .fill(Theme.Colors.terracotta.opacity(0.12))
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
    
    // MARK: - About the App Card
    private var aboutAppCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("ABOUT THE APP")
                .font(.system(size: 11, weight: .bold))
                .tracking(1.4)
                .foregroundColor(.secondary)
            
            Text("TimeCapsule is a quiet digital vault for letters to your future self, personal predictions, and photographs sealed in time until the exact date you choose.")
                .font(Theme.Typography.serifBody)
                .lineSpacing(6)
                .foregroundColor(.primary)
            
            Divider()
                .background(Theme.Colors.adaptiveBorder)
            
            VStack(alignment: .leading, spacing: 14) {
                pillarRow(
                    icon: "hourglass",
                    color: Theme.Colors.antiqueGold,
                    title: "Ironclad Time Lock",
                    subtitle: "Messages and photos stay strictly sealed until their scheduled moment arrives."
                )
                
                pillarRow(
                    icon: "clock.badge.checkmark",
                    color: Theme.Colors.terracotta,
                    title: "1-Hour Grace Window",
                    subtitle: "Adjust or cancel within 60 minutes of sealing before the capsule locks permanently."
                )
                
                pillarRow(
                    icon: "lock.shield.fill",
                    color: Theme.Colors.emerald,
                    title: "Private Cloud Backup",
                    subtitle: "Authenticated with Firebase and backed up safely to your private cloud vault."
                )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
    
    private func pillarRow(icon: String, color: Color, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.12))
                    .frame(width: 34, height: 34)
                
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.Typography.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
    
    // MARK: - Developer Card
    private var developerCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("DESIGNED & DEVELOPED BY")
                .font(.system(size: 11, weight: .bold))
                .tracking(1.4)
                .foregroundColor(.secondary)
            
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Theme.Colors.terracotta.opacity(0.14))
                        .frame(width: 48, height: 48)
                    
                    Text("AA")
                        .font(.system(size: 16, weight: .semibold, design: .serif))
                        .foregroundColor(Theme.Colors.terracotta)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(developerName)
                        .font(Theme.Typography.serifTitle)
                        .foregroundColor(.primary)
                    
                    Text("Creator & iOS Developer")
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Divider()
                .background(Theme.Colors.adaptiveBorder)
            
            // Contact Links
            VStack(spacing: 10) {
                // Email Row with Open Mail + Quick Copy
                HStack(spacing: 10) {
                    Button {
                        HapticFeedback.shared.light()
                        if let mailURL = URL(string: "mailto:\(developerEmail)") {
                            openURL(mailURL)
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "envelope.fill")
                                .font(.system(size: 15))
                                .foregroundColor(Theme.Colors.terracotta)
                                .frame(width: 24)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Email")
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(.secondary)
                                Text(developerEmail)
                                    .font(Theme.Typography.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                            }
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(TactileRowButtonStyle())
                    
                    Button {
                        UIPasteboard.general.string = developerEmail
                        HapticFeedback.shared.selectionChanged()
                        withAnimation(Theme.AnimationCurve.gestureSpring) {
                            copiedEmail = true
                        }
                        Task {
                            try? await Task.sleep(nanoseconds: 1_800_000_000)
                            withAnimation(Theme.AnimationCurve.crossFade) {
                                copiedEmail = false
                            }
                        }
                    } label: {
                        Image(systemName: copiedEmail ? "checkmark" : "doc.on.doc")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(copiedEmail ? Theme.Colors.emerald : .secondary)
                            .contentTransition(.symbolEffect(.replace))
                            .frame(width: 34, height: 34)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill((copiedEmail ? Theme.Colors.emerald : Color.secondary).opacity(0.10))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(copiedEmail ? "Email copied" : "Copy email address")
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Theme.Colors.adaptiveBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Theme.Colors.adaptiveBorder, lineWidth: 1)
                )
                
                // GitHub Row
                Button {
                    HapticFeedback.shared.light()
                    openURL(developerGitHubURL)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "chevron.left.forwardslash.chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.Colors.antiqueGold)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("GitHub")
                                .font(Theme.Typography.caption)
                                .foregroundColor(.secondary)
                            Text(developerGitHubHandle)
                                .font(Theme.Typography.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Theme.Colors.adaptiveBackground)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Theme.Colors.adaptiveBorder, lineWidth: 1)
                    )
                }
                .buttonStyle(TactileRowButtonStyle())
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

// MARK: - Subtle Tactile Helpers
private struct TactileRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(Theme.AnimationCurve.tactilePress, value: configuration.isPressed)
    }
}

private extension View {
    func staggeredReveal(visible: Bool, delay: Double, reduceMotion: Bool) -> some View {
        self
            .opacity(visible ? 1 : 0)
            .scaleEffect(reduceMotion || visible ? 1.0 : 0.98)
            .offset(y: reduceMotion || visible ? 0 : 8)
            .animation(
                reduceMotion
                    ? .easeOut(duration: 0.18)
                    : Theme.AnimationCurve.gestureSpring.delay(delay),
                value: visible
            )
    }
}
