import SwiftUI

struct StarRatingView: View {
    @Binding var rating: Int
    var maxRating = 5
    var size: CGFloat = 20

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(star <= rating ? Theme.warning : Theme.textTertiary)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        rating = (rating == star) ? 0 : star
                    }
            }
        }
    }
}

/// Read-only version for compact display
struct StarRatingLabel: View {
    let rating: Int
    var size: CGFloat = 10

    var body: some View {
        if rating > 0 {
            HStack(spacing: 1) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .font(.system(size: size))
                        .foregroundStyle(star <= rating ? Theme.warning : Theme.textTertiary.opacity(0.4))
                }
            }
        }
    }
}
