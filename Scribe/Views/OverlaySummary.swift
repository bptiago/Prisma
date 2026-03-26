import SwiftUI

struct overlaysummary: View {
    @Binding var prompt: String

    var maxCharacters: Int = 100
    var onClose: () -> Void = {}
    var onConfirm: () -> Void = {}

    var body: some View {
        VStack(alignment: .center, spacing: 23) {
            header
            description
            inputSection
            provisionalButton
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(width: 369, alignment: .top)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(
            color: Color(red: 0.56, green: 0.63, blue: 0.73).opacity(0.15),
            radius: 2.5,
            x: 0,
            y: 3
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    Color(red: 0.9, green: 0.91, blue: 0.92),
                    lineWidth: 2
                )
        )
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("Deixe essa transcrição mais útil")
                .font(.system(size:18, weight: .semibold))
                .foregroundColor(.black)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(Color(red: 0.24, green: 0.15, blue: 0.12))
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
        }
    }

    private var description: some View {
        Text("Insira o item que você deseja visualizar no seu resumo")
            .font(.system(size: 14, weight: .regular))
            .foregroundColor(.black)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Insira seu prompt", text: limitedPrompt)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.black)
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
                
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 0.96, green: 0.96, blue: 0.96))
                )

            Text("max caracteres: \(maxCharacters)")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(Color(red: 0.46, green: 0.47, blue: 0.58))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var provisionalButton: some View {
        Button(action: onConfirm) {
            Text("Pronto")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
        }
        .buttonStyle(.plain)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            stops: [
                                .init(color: Color(red: 0.21, green: 0.13, blue: 0.16), location: 0.00),
                                .init(color: Color(red: 0.15, green: 0.13, blue: 0.04), location: 1.00)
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

    private var limitedPrompt: Binding<String> {
        Binding(
            get: { prompt },
            set: { newValue in
                prompt = String(newValue.prefix(maxCharacters))
            }
        )
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var prompt = ""

        var body: some View {
            ZStack {
                Color.black.opacity(0.85)
                    .ignoresSafeArea()

                overlaysummary(
                    prompt: $prompt,
                    onClose: {},
                    onConfirm: {}
                )
            }
        }
    }

    return PreviewWrapper()
}
