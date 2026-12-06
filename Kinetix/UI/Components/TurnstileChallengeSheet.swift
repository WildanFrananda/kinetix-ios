import SwiftUI

struct TurnstileChallengeSheet: View {
    let challengeURL: URL
    let onToken: (String) -> Void
    let onCancel: () -> Void
    let onError: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: KinetixTheme.spacingMedium) {
                VStack(alignment: .leading, spacing: KinetixTheme.spacingXSmall) {
                    Text(.turnstileChallengeTitle)
                        .font(KinetixTypography.title)
                        .foregroundStyle(KinetixPalette.textPrimary)

                    Text(.turnstileChallengeSubtitle)
                        .font(KinetixTypography.subheadline)
                        .foregroundStyle(KinetixPalette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                TurnstileWebView(
                    challengeURL: challengeURL,
                    onToken: onToken,
                    onError: onError,
                )
                .frame(maxWidth: .infinity, minHeight: 112, maxHeight: 160)
                .clipShape(RoundedRectangle(cornerRadius: KinetixTheme.cornerRadiusCard))

                Spacer(minLength: 0)
            }
            .padding(.horizontal, KinetixTheme.spacingLarge)
            .padding(.top, KinetixTheme.spacingMedium)
            .background(KinetixPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: onCancel) {
                        Text(.turnstileChallengeCancel)
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(false)
    }
}
