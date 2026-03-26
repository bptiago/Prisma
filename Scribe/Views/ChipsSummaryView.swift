import SwiftUI

struct ChipsSummaryView: View {
    let title: String
    var systemImage: String? = nil

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white)
            }

            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
        }
        .padding(12)
        .frame(height: 36, alignment: .center)
        .background(Color(red: 0.21, green: 0.13, blue: 0.16))
        .cornerRadius(100)
    }
}

#Preview {
    VStack(spacing: 16) {
        HStack(spacing: 12) {
            ChipsSummaryView(
                title: "2 pessoas",
                systemImage: "person.2"
            )

            ChipsSummaryView(
                title: "1h30",
                systemImage: "clock"
            )

            ChipsSummaryView(
                title: "Sprint"
            )
        }
        .padding()
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.white)
}
