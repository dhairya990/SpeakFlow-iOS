//
//  PremiumSubscriptionView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Premium Subscription - Scroll-Free UX
//

import SwiftUI

enum PremiumPlan: String, CaseIterable {
    case yearly
    case monthly
}

struct PremiumSubscriptionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPlan: PremiumPlan = .yearly

    var onClose: (() -> Void)?
    var onSubscribe: ((PremiumPlan) -> Void)?

    var body: some View {
        GeometryReader { geometry in
            let safeTop = geometry.safeAreaInsets.top

            ZStack(alignment: .topTrailing) {
                premiumBackground

                VStack(spacing: 0) {
                    upperSection(topInset: safeTop + 52)
                        .frame(maxHeight: .infinity)

                    subscriptionDock(safeBottom: geometry.safeAreaInsets.bottom)
                }

                closeButton
                    .padding(.top, safeTop + 32)
                    .padding(.trailing, 24)
                    .zIndex(10)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
    }

    // MARK: - Background

    private var premiumBackground: some View {
        ZStack {
            AppColors.premiumPageBackground
                .ignoresSafeArea()

            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppColors.primary.opacity(0.12), AppColors.tertiary.opacity(0.05)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .blur(radius: 80)
                .offset(x: 150, y: -100)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppColors.primary.opacity(0.12), AppColors.tertiary.opacity(0.05)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .blur(radius: 80)
                .offset(x: -120, y: 300)
        }
    }

    // MARK: - Close button

    private var closeButton: some View {
        Button {
            if let onClose { onClose() } else { dismiss() }
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.onSurfaceVariant)
                .frame(width: 36, height: 36)
                .background(.white.opacity(0.55), in: Circle())
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 0.5))
                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
        }
        .buttonStyle(PremiumPressStyle())
        .accessibilityLabel("Close")
    }

    // MARK: - Upper section (no scroll)

    private func upperSection(topInset: CGFloat) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)

            VStack(spacing: 12) {
                premiumBadge

                Text("Unlock Full Fluency")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(AppColors.primary)
                    .multilineTextAlignment(.center)

                Text("Join Julian and thousands of others on the path to confident speech.")
                    .font(.system(size: 15))
                    .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .frame(maxWidth: 280)
            }
            .padding(.bottom, 16)

            VStack(spacing: 8) {
                CompactFeatureRow(
                    icon: "brain.head.profile",
                    iconColor: AppColors.primary,
                    iconBackground: AppColors.primary.opacity(0.10),
                    title: "AI Speech Analysis",
                    subtitle: "Real-time daily speech feedback."
                )
                CompactFeatureRow(
                    icon: "scope",
                    iconColor: AppColors.secondary,
                    iconBackground: AppColors.secondaryContainer.opacity(0.20),
                    title: "Advanced Detection",
                    subtitle: "Identify secondary behaviors & blocks."
                )

                HStack(spacing: 24) {
                    benefitChip("15+ Techniques")
                    benefitChip("Cloud Sync")
                }
                .padding(.vertical, 4)
            }

            Spacer(minLength: 8)
        }
        .padding(.horizontal, 20)
        .padding(.top, topInset)
    }

    private var premiumBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill")
                .font(.system(size: 12))
            Text("PREMIUM")
                .font(.system(size: 10, weight: .bold))
                .tracking(1)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(AppColors.premiumGradient, in: Capsule())
        .shadow(color: AppColors.primary.opacity(0.15), radius: 4, y: 2)
        .ballBounce(distance: 8, fallDuration: 0.25, riseDuration: 0.55, restDuration: 0.4)
    }

    private func benefitChip(_ text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 18))
                .foregroundStyle(AppColors.primary)
            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.7))
        }
    }

    // MARK: - Subscription dock (pinned bottom)

    private func subscriptionDock(safeBottom: CGFloat) -> some View {
        VStack(spacing: 12) {
            // Extra top inset so the yearly "Best Value" pill isn't clipped by the dock edge.
            Color.clear.frame(height: 4)

            PremiumPlanCard(
                title: "Yearly",
                subtitle: "7-day free trial",
                price: "$59.99/yr",
                subprice: "($4.99/mo)",
                badge: "Best Value",
                isSelected: selectedPlan == .yearly,
                isCompact: true
            ) {
                selectedPlan = .yearly
            }

            PremiumPlanCard(
                title: "Monthly",
                subtitle: "Flexible, cancel anytime",
                price: "$9.99/mo",
                subprice: nil,
                badge: nil,
                isSelected: selectedPlan == .monthly,
                isCompact: true
            ) {
                selectedPlan = .monthly
            }

            Button {
                onSubscribe?(selectedPlan)
            } label: {
                HStack(spacing: 8) {
                    Text(ctaTitle)
                        .font(.system(size: 16, weight: .semibold))
                    Image(systemName: "arrow.forward")
                        .font(.system(size: 18, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(AppColors.premiumGradient)
                .clipShape(Capsule())
                .shadow(color: AppColors.primary.opacity(0.10), radius: 8, y: 4)
            }
            .buttonStyle(PremiumPressStyle())
            .padding(.top, 4)

            Text("Trial ends in 7 days. You won't be charged until then.\nCancel anytime in App Store settings.")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(2)

            HStack(spacing: 24) {
                dockLink("Restore")
                dockLink("Terms")
                dockLink("Privacy")
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, safeBottom + 12)
        .background {
            if #available(iOS 16.0, *) {
                UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)
                    .fill(.white.opacity(0.8))
                    .background(.ultraThinMaterial, in: UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
                    .overlay(
                        UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)
                            .stroke(Color.white.opacity(0.8), lineWidth: 0.5)
                    )
                    .shadow(color: .black.opacity(0.05), radius: 20, y: -10)
                    .ignoresSafeArea(edges: .bottom)
            } else {
                // Fallback on earlier versions
            }
        }
    }

    private var ctaTitle: String {
        selectedPlan == .yearly ? "Start Free Trial & Subscribe" : "Subscribe Now"
    }

    private func dockLink(_ title: String) -> some View {
        Button(title) {}
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.6))
    }
}

// MARK: - Compact feature row

private struct CompactFeatureRow: View {
    let icon: String
    let iconColor: Color
    let iconBackground: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 40, height: 40)
                .background(iconBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppColors.onSurface)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.7))
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white.opacity(0.7))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.8), lineWidth: 1)
                )
        }
    }
}

// MARK: - Plan card

private struct PremiumPlanCard: View {
    let title: String
    let subtitle: String
    let price: String
    let subprice: String?
    let badge: String?
    let isSelected: Bool
    var isCompact: Bool = false
    let onSelect: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onSelect) {
                planCardContent
            }
            .buttonStyle(.plain)

            if let badge {
                Text(badge.uppercased())
                    .font(.system(size: 9, weight: .bold))
                    .tracking(0.5)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(AppColors.premiumGradient, in: Capsule())
                    .shadow(color: AppColors.primary.opacity(0.15), radius: 4, y: 2)
                    .padding(.trailing, 24)
                    .offset(y: -10)
                    .allowsHitTesting(false)
                    .zIndex(1)
            }
        }
        .padding(.top, badge != nil ? 10 : 0)
    }

    private var planCardContent: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppColors.onSurface)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.7))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(price)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(isSelected ? AppColors.primary : AppColors.onSurface)
                if let subprice {
                    Text(subprice)
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.6))
                }
            }
        }
        .padding(isCompact ? 16 : 24)
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white.opacity(0.7))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    isSelected ? AppColors.primary.opacity(0.6) : AppColors.outlineVariant,
                    lineWidth: 2
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AppColors.primary.opacity(isSelected ? 0.05 : 0), lineWidth: 2)
                .padding(-1)
        )
    }
}

// MARK: - Press style

private struct PremiumPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}

#Preview {
    PremiumSubscriptionView()
}
