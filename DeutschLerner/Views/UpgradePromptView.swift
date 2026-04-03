import SwiftUI

struct UpgradePromptView: View {
    @Environment(StoreManager.self) private var storeManager
    @Environment(\.dismiss) private var dismiss

    var feature: String = ""

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.textSecondary)
                        .font(.title3)
                }
            }

            Image(systemName: "crown.fill")
                .font(.system(size: 56))
                .foregroundStyle(Theme.warning)

            Text("Upgrade to Pro")
                .font(.title.bold())
                .foregroundStyle(Theme.textPrimary)

            if !feature.isEmpty {
                Text(feature)
                    .font(.callout)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            // Feature list
            VStack(alignment: .leading, spacing: 12) {
                proFeatureRow("Unlimited translations", icon: "text.book.closed")
                proFeatureRow("Unlimited saved words", icon: "bookmark.fill")
                proFeatureRow("Full flashcard access", icon: "rectangle.on.rectangle.angled")
                proFeatureRow("All 8 dictionaries", icon: "character.book.closed")
                proFeatureRow("Star ratings for words", icon: "star.fill")
                proFeatureRow("Purple & Ivory themes", icon: "paintpalette.fill")
                proFeatureRow("Flashcard reminders", icon: "bell.fill")
            }
            .padding()
            .background(Theme.bgCard)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))

            // Purchase button
            Button {
                Task { await storeManager.purchase() }
            } label: {
                Group {
                    if case .purchasing = storeManager.purchaseState {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Unlock Pro — \(storeManager.proProduct?.displayPrice ?? "$4.99")")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
            .controlSize(.large)
            .disabled({
                if case .purchasing = storeManager.purchaseState { return true }
                return false
            }())

            // Restore
            Button {
                Task { await storeManager.restorePurchases() }
            } label: {
                Text("Restore Purchase")
                    .font(.callout)
                    .foregroundStyle(Theme.textSecondary)
            }

            // Status messages
            switch storeManager.purchaseState {
            case .purchased:
                Label("Purchase successful!", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Theme.success)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                    }
            case .restored:
                Label("Purchase restored!", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Theme.success)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                    }
            case .failed(let message):
                Text(message)
                    .font(.caption)
                    .foregroundStyle(Theme.danger)
            default:
                EmptyView()
            }

            Spacer()
        }
        .padding()
        .background(Theme.bg)
    }

    private func proFeatureRow(_ text: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.accent)
                .frame(width: 24)
            Text(text)
                .font(.callout)
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Image(systemName: "checkmark")
                .font(.caption.bold())
                .foregroundStyle(Theme.success)
        }
    }
}
