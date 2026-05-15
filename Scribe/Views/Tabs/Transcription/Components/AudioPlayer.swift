//
//  AudioPlayer.swift
//  Scribe
//
//  Created by Tiago Prestes on 30/03/26.
//

import SwiftUI


struct AudioPlayer: View {
    @Bindable var viewModel: AudioPlayerViewModel
    var customAction: (() -> Void)? = nil
    private let cornerRadius: CGFloat = 100

    var body: some View {
        HStack(spacing: Spacing.sm) {
            PlayerButton(
                isPlaying: $viewModel.isPlaying,
                action: customAction ?? viewModel.playPause
            )
            ProgressBar(
                progress: $viewModel.progress,
                onDrag: viewModel.seek
            )
        }
        .padding(.horizontal, Padding.md)
        .padding(.vertical, Padding.sm)
        .background(.base)
        .clipShape(.rect(cornerRadius: cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(Color(uiColor: .systemGray5), lineWidth: 2)
        }
    }
}

private struct PlayerButton: View {
    @Binding var isPlaying: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            CircledImage(
                imageName: isPlaying ? "waveform" : "play.fill",
                size: .medium,
                foregroundColor: .white,
                backgroundStyle: AnyShapeStyle(.gradientStart)
            )
            .overlay {
                Circle()
                    .stroke(Color(uiColor: .systemGray5), lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct ProgressBar: View {
    private let height: CGFloat = 25
    @Binding var progress: Double
    var onDrag: (Double) -> Void
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 100)
                    .fill(Gradient.accentGradient)
                    .frame(height: height)
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(uiColor: .systemGray5), lineWidth: 2)
                RoundedRectangle(cornerRadius: 100)
                    .fill(Color.white.opacity(0.2))
                    .frame(
                        width: geometry.size.width * CGFloat(progress),
                        height: height
                    )
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let width = geometry.size.width
                        let newProgress = Double(value.location.x / width)
                        progress = min(max(newProgress, 0), 1)
                        onDrag(progress)
                    }
            )
        }
        .frame(height: height)
    }
}


#Preview {
    @Previewable @State var v = AudioPlayerViewModel()
    AudioPlayer(viewModel: v)
}
