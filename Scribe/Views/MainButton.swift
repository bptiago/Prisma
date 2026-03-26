import SwiftUI

struct GenerateTranscriptionButton: View {
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "waveform")
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(.white)
                    .frame(width: 16, height: 16)

                Text("Gerar Transcrição")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .frame(maxWidth: .infinity, alignment: .center)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                stops: [
                                    .init(color: Color(red: 0.21, green: 0.13, blue: 0.16), location: 0.0),
                                    .init(color: Color(red: 0.15, green: 0.13, blue: 0.04), location: 1.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(
                            Color(red: 0.41, green: 0.41, blue: 0.47).opacity(0.5),
                            lineWidth: 3
                        )
                }
            )
        }
//        .disabled(true)
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        Color(.systemGray5).ignoresSafeArea()

        GenerateTranscriptionButton {
            print("Tapped")
        }
        .padding(.horizontal, 48)
    }
}
