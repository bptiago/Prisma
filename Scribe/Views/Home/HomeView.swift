//
//  HomeView.swift
//  Scribe
//
//  Created by Tiago Prestes on 19/03/26.
//

import SwiftUI
internal import UniformTypeIdentifiers
import RevenueCat
import RevenueCatUI

struct HomeView: View {
    @Environment(Coordinator.self) private var coordinator
    @State private var homeViewModel: HomeViewModel

    init(viewModel: HomeViewModel = HomeViewModel()) {
        _homeViewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        VStack() {
            Text(String(localized: .homeLabelTitle))
                .font(.title2)
                .fontWeight(.medium)
                .foregroundStyle(.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: Spacing.lg) {
                Picker("picker", selection: $homeViewModel.pickerSelection) {
                    Text(String(localized: .homeControlButtonImport))
                        .tag(PickerSelection.importFile)
//                    Text(String(localized: .homeControlButtonRecord))
//                        .tag(PickerSelection.record)
                }
                .pickerStyle(.segmented)
                
                switch homeViewModel.pickerSelection {
                case .importFile:
                    ImportFileSection()
                        .environment(homeViewModel)
                case .record:
                    RecordSection()
                }
            }
            .padding(.horizontal, Padding.md)
            .padding(.vertical, Padding.lg)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.borderFill, lineWidth: 1)
            )
            
            Spacer()
        }
        .padding(.horizontal, Padding.md)
        .safeAreaPadding(.vertical)
        .animation(.easeInOut, value: homeViewModel.importedFile)
        .safeAreaInset(edge: .bottom) { OnboardingButton() }
        .fileImporter(
            isPresented: $homeViewModel.isFileImporterPresented,
            allowedContentTypes: [.mp3, .wav, .audio],
            onCompletion: { result in
                switch result {
                case .success(let url):
                    homeViewModel.setImportedFile(with: url)
                case .failure(let error):
                    homeViewModel.handleError(error)
                }
            }
        )
        .onAppear {
            homeViewModel.setCoordinator(with: coordinator)
        }
        .fullScreenCover(isPresented: $homeViewModel.isPaywallPresented) {
            PaywallView(displayCloseButton: false)
                .onPurchaseCompleted { customerInfo in
                    homeViewModel.isPaywallPresented = false
                }
                .onRestoreCompleted { customerInfo in
                    if customerInfo.entitlements["Prisma Pro"]?.isActive == true {
                        homeViewModel.isPaywallPresented = false
                    }
                }
        }
        .task {
            await homeViewModel.checkAccessOnAppear()
        }
        .background(.base)
    }
}

private struct ImportFileSection: View {
    @Environment(HomeViewModel.self) private var homeViewModel
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            Button {
                homeViewModel.presentFileImporter()
            } label: {
                Rectangle()
                    .frame(height: 188)
                    .foregroundStyle(Gradient.accentGradient)
                    .clipShape(.rect(cornerRadius: 16))
                    .overlay(alignment: .trailing) { PolygonBackground() }
                    .overlay {
                        VStack(spacing: Spacing.md) {
                            CircledImage(
                                imageName: "square.and.arrow.down",
                                size: .large,
                                backgroundStyle: AnyShapeStyle(.base)
                            )
                            
                            VStack(spacing: Spacing.sm) {
                                Text(String(localized: .homeControlImportLabelImport))
                                    .font(.body.bold())
                                    .foregroundStyle(.white)
                                
                                Text(String(localized: .homeControlImportLabelFiles))
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                        }
                    }
            }
            .buttonStyle(.plain)
            
            if let file = homeViewModel.importedFile {
                FileCard(file: file)
                
                RoundedButton(
                    label: String(localized: .homeButtonSubmit),
                    imageName: "waveform",
                    isLoading: homeViewModel.isLoading
                ) {
                    homeViewModel.generateTranscript(file)
                }
            }
        }
    }
}

private struct FileCard: View {
    @Environment(HomeViewModel.self) private var homeViewModel
    let file: ImportedFile
    
    var body: some View {
        HStack {
            Image(systemName: "line.3.horizontal.button.angledtop.vertical.right.fill")
                .font(.title)
                .foregroundStyle(Gradient.accentGradient)
            
            VStack(alignment: .leading) {
                Text("\(file.name)")
                    .lineLimit(1)
                Text(String(format: "%0.2f MB", Double(file.size) / 1024 / 1024))
            }
            .font(.caption)
            .foregroundStyle(.textPrimary)
            
            Spacer()
            
            Button {
                homeViewModel.removeImportedFile()
            } label: {
                CircledImage(
                    imageName: "trash",
                    size: .medium,
                    foregroundColor: .red
                )
            }
        }
        .padding(Padding.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.backgroundFill)
        .clipShape(.rect(cornerRadius: 16))
    }
}

private struct RecordSection: View {
    var body: some View {
        EmptyView()
    }
}

private struct OnboardingButton: View {
    @Environment(Coordinator.self) private var coordinator
    @State private var isSelected = false

    var body: some View {
        HStack {
            Spacer()
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 90, height: 54)
                .overlay {
                    TabBarActionButton(
                        icon: "questionmark",
                        isSelected: .constant(false),
                        action: { coordinator.push(.onboarding) }
                    )
                }
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 0)
        }
        .safeAreaPadding(.horizontal)
    }
}

#Preview {
    @Previewable @State var c = Coordinator()
    let vm = HomeViewModel()

    HomeView(viewModel: vm)
        .environment(Coordinator())
        .onAppear {
            vm.setImportedFile(with: ImportedFile.mock)
        }
}
