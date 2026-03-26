import SwiftUI

struct SummaryBttn: View {
    var title: String = "Especifique seu foco com a transcrição para filtrarmos sua busca"
    var buttonTitle: String = "Quero focar em"
    var onFocusTap: () -> Void = {}

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = min(proxy.size.width - 48, 402)

            VStack {
                Spacer()

                ZStack {
                    blurredBackground(width: cardWidth)

                    VStack(alignment: .center, spacing: 15) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)

                        Text(title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity)

                        Button(action: onFocusTap) {
                            Text(buttonTitle)
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(Color(red: 0.22, green: 0.13, blue: 0.19))
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 18)
//                    .frame(width: cardWidth, minHeight: 155, maxHeight: 155, alignment: .center)
                    .background(
                        LinearGradient(
                            stops: [
                                .init(color: Color(red: 0.14, green: 0.13, blue: 0.03), location: 0.00),
                                .init(color: Color(red: 0.22, green: 0.13, blue: 0.19), location: 1.00)
                            ],
                            startPoint: UnitPoint(x: 0.5, y: 0),
                            endPoint: UnitPoint(x: 0.5, y: 1)
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .frame(width: cardWidth, height: 233)
                .padding(.bottom, 24)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
    }

    private func blurredBackground(width: CGFloat) -> some View {
        VStack(alignment: .center, spacing: 10) {
            EmptyView()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 0)
        .frame(width: width, height: 233, alignment: .center)
        .background(
            LinearGradient(
                stops: [
                    .init(color: .white, location: 0.00),
                    .init(color: .white.opacity(0.05), location: 1.00)
                ],
                startPoint: UnitPoint(x: 0.5, y: 0.29),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        )
        .blur(radius: 1)
    }
}

#Preview {
    ZStack {
        Color(red: 0.95, green: 0.95, blue: 0.97)
            .ignoresSafeArea()

        SummaryBttn()
    }
}
