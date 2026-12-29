import SwiftUI

struct RatingBadge: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(CineScopeTheme.secondary)
            Text(String(format: "%.1f", rating))
                .font(.caption.weight(.bold))
                .foregroundColor(CineScopeTheme.textPrimary)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(CineScopeTheme.background.opacity(0.84))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
