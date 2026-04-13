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

    // PROVISORY
    @State var isLoading = false
    let generativeService = OpenAIService()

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
            
            Button("Test") {
                generateSummary(text: mock)
            }
            .disabled(isLoading)
        }
        .padding(.horizontal, Padding.md)
        .animation(.easeInOut, value: homeViewModel.importedFile)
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
        .sheet(isPresented: $homeViewModel.isPaywallPresented) {
            // TODO: CHECK IF THIS CAN GO INTO COORDINATOR
            // triggers if user has maxxed out on free tries
            PaywallView(displayCloseButton: true)
                .onPurchaseCompleted { customerInfo in
                    homeViewModel.isPaywallPresented = false
                }
        }
        .background(.base)
    }
    
    func generateSummary(text: String) {
        defer { isLoading = false }
        isLoading = true

        Task {
            do {
                print("cliclou")
                let response = try await generativeService.multisessionProcessing(
                    for: text,
                    section: .primarySection
                )
                print(response)
//                async let decisionsProcess = generativeService.multisessionProcessing(
//                    for: text,
//                    section: .secundarySection
//                )
//                async let nextStepsProcess = generativeService.multisessionProcessing(
//                    for: text,
//                    section: .tertiarySection
//                )

//                let context = try await contextProcess
//                let desicions = try await decisionsProcess
//                let nextSteps = try await nextStepsProcess

//                let summaryItems: [SummaryItem] = [
//                    .init(title: String(localized: .summaryPointsPrimary), text: context.description),
//                    .init(title: String(localized: .summaryPointsSecondary), text: desicions.description),
//                    .init(title: String(localized: .summaryPointsTertiary), text: nextSteps.description),
//                ]

//                for l in summaryItems {
//                    print(l)
//                }
            } catch {
                print(error.localizedDescription)
            }
        }
    }

    private let mock: String = """
        When facilitating usability testing, introducing the participant to the session is extremely important. It can help to reassure participants, make them feel comfortable, and set their expectations for the session. We'll show you how we typically welcome test participants. I'll play the facilitator for this demo. And I'll be the participant. So if you'd like to take a seat over here, and I'll sit here. Okay. So Kate, thanks for coming in today. So before we get started, I just want to give you a little bit of information about the session and what to expect. So as you know, the session will last for sixty minutes. Your participation is voluntary, so if you do want to take a break or stop the session, that's absolutely fine. Feel free to let me know. Um, also, if you have questions about how the session will proceed, feel free to, to ask me at any point. Part of this study, Kate, is to look at, um, the design of this particular website that you're going to be using, and I'm gonna be asking you to do some activities on this website and to give your feedback. So we're really doing this to learn how we can make this design easier for people to use. Okay. As you're working on your activities, it'd be really helpful if you could try and think out loud. Mm. So let me know what you're thinking as you're sort of moving through the site. If you're reading anything, perhaps read a little bit of it out loud. If you're clicking on a link, maybe tell me what you're expecting to find there. Okay. And feel free to be open and honest with anything that comes to mind. Um, you know, your feedback is going to be really helpful for us to improve this particular design. So I'll be giving you quite a few different activities to do on the website today. Some of these are gonna be short, and others are going to be longer. Um, please just work at your own pace, so do whatever you would do normally. Please imagine, you know, I'm not here, and you're at home trying these activities in your own spare free time. Okay. When you complete an activity or if you would like to stop, um, please just let me know. You can say, "I'm done," or, "I'd like to stop here," and that'll be really helpful for me to know to move you on to the next activity. Um, just to let you know, we're not testing you in any shape or form. Okay. [laughs] We're testing the design. So, um, please feel free to be open and honest about what you think about it. Um, if there's something that you're struggling with, please feel free to share that with us. That's helpful information for us to learn so that we can improve, um, that experience for other people. Yeah, all right. So Kate, just to let you know, I'll be taking notes as you work, um, on your activities, and I'll probably be quiet for most of the time. Um, I may jump in and ask a question, and I might also direct you to a different area of, uh, the website or move you on to another activity. Um, that's just part of the process, so I just want you to make you aware of that. As you probably noticed in the consent form that you filled out, we're planning to record the session, so we'd love to record, um, you know, what we're talking about, also the screen, and also through the webcam here as well. Would that be okay with you? Yeah, that's fine. Okay, great. Thank you. It's a good idea to keep an intro script with you during the session. That way, you'll make sure to communicate all these important points to your participant. After you've run lots of sessions, you'll probably find that you need to rely on your script less and less. Eventually, you might be comfortable with a simple bulleted list of points instead of a full script.
        """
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
                                size: .large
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

#Preview {
    @Previewable @State var c = Coordinator()
    let vm = HomeViewModel()

    HomeView(viewModel: vm)
        .environment(Coordinator())
        .onAppear {
            vm.setImportedFile(with: ImportedFile.mock)
        }
}
