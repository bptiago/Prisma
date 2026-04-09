//
//  SummaryViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 06/04/26.
//

import Foundation

@Observable
class SummaryViewModel {
    private let generativeService: GenerativeService
    var focusPrompt: String = ""
    private(set) var summaryItems: [SummaryItem] = [
        .init(
            title: String(localized: .summaryPointsPrimary),
            text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"
        ),
        .init(
            title: String(localized: .summaryPointsSecondary),
            text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"
        ),
        .init(
            title: String(localized: .summaryPointsTertiary),
            text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"
        )
    ]
    // SummaryItem, como fazer isso?
    // passar um prompt de processamento específico para cada caso (context, decisions, next steps)
    // - precisa criar uma struct @Generative que retorna um string de resumo.
    // - precisa criar uma struct @Generative para retornar informações para os CHIPS. deve ser um string que contem 1 ou 2 palavras (se é uma reunião de sprint, se é uma entrevista, se é um teste etc.) basicamente o tipo de finalidade daquele audio
    // criar uma função beautificar o prompt após o processamento recursivo
    // adicionar o resultado em summaryitems (serão 4 por padrão ent. chips, context, decisions, next steps)

    init(generativeService: GenerativeService = GenerativeService()) {
        self.generativeService = generativeService
    }

    func generateSummary(text: String) {
        clearPrompt()

        Task {
            do {
                let _ = try await generativeService.multisessionProcessing(for: text)
            } catch {
                print("Generation Error: \(error.localizedDescription)")
            }
        }
    }

    private func clearPrompt() {
        focusPrompt = ""
    }

    func handleError(_ error: Error) {
        if let fileError = error as? FileException {
            self.presentError(with: fileError.message)
        } else if let scribeError = error as? ScribeException {
            self.presentError(with: scribeError.message)
        } else {
            self.presentError(with: String(localized: .errorUnknownMessage))
        }
    }

    private func presentError(with message: String) {
//        coordinator?.present(toast: .error(message))
    }
}
