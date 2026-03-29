//
//  HomeView.swift
//  Scribe
//
//  Created by Tiago Prestes on 19/03/26.
//

import SwiftUI
internal import UniformTypeIdentifiers

// (in order of pritority)
// TODO: apple intelligence setup to resume transcript
// TODO: make feedback toast appear when error happens
// TODO: allow to select files outside the app and open then with the menu
// TODO: allow multiple file selection

struct HomeView: View {
    @Environment(Coordinator.self) private var coordinator
    @State private var homeViewModel = HomeViewModel()
    let service = GenerativeService()
    
    var body: some View {
        VStack() {
            Text("home.label.title")
                .font(.title2)
                .fontWeight(.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: Spacing.lg) {
                Picker("picker", selection: $homeViewModel.pickerSelection) {
                    Text("home.control.button.import").tag(PickerSelection.importFile)
                    Text("home.control.button.record").tag(PickerSelection.record)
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
                    .stroke(.black.opacity(0.1), lineWidth: 1)
            )
            
            Spacer()
            
            Button("Test") {
                generateSummary(text: mock)
            }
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
                    // should show feedback message.
                    homeViewModel.setError(with: error)
                }
            }
        )
        .onAppear {
            homeViewModel.setCoordinator(with: coordinator)
        }
    }
    
    private func generateSummary(text: String) {
        Task {
            do {
                let _ = try await service.multisessionProcessing(for: text)
            } catch {
                print("Generation Error: \(error.localizedDescription)")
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
                    .overlay(alignment: .trailing) {
                        Image(.polygon)
                            .resizable()
                            .offset(x: 80)
                            .clipped()
                    }
                    .overlay {
                        VStack(spacing: Spacing.md) {
                            CircledImage(
                                imageName: "square.and.arrow.down",
                                size: .large
                            )
                            .foregroundStyle(Gradient.accentGradient)
                            
                            VStack(spacing: Spacing.sm) {
                                Text("home.control.import.label.import")
                                    .font(.body.bold())
                                    .foregroundStyle(.white)
                                
                                Text("home.control.import.label.files")
                                    .font(.caption)
                                    .foregroundStyle(
                                        Color(uiColor: .systemGray4)
                                    )
                            }
                        }
                    }
            }
            .buttonStyle(.plain)
            
            if let file = homeViewModel.importedFile {
                FileCard(file: file)
                
                RoundedButton(label: String(localized: .homeButtonSubmit)) {
                    homeViewModel.generateTranscript(file)
                }
                .disabled(homeViewModel.isLoading)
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
            
            VStack {
                Text("\(file.name).\(file.ext)")
                    .lineLimit(1)
                Text(String(format: "%0.2f MB", Double(file.size) / 1024 / 1024))
            }
            .font(.caption)
            .foregroundStyle(.primary)
            
            Spacer()
            
            Button {
                homeViewModel.removeImportedFile()
            } label: {
                CircledImage(
                    imageName: "trash",
                    size: .medium
                )
                .foregroundStyle(.red)
                
            }
            .buttonStyle(.plain)
        }
        .padding(Padding.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.appLightGray)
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
    HomeView()
        .environment(c)
}
