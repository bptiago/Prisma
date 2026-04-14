import SwiftUI
import UIKit

func exportPDF<Content: View>(@ViewBuilder content: () -> Content) -> URL {
    let a4Width: CGFloat = 595
    let margin: CGFloat = 40
    let contentWidth = a4Width - margin * 2

    let renderer = ImageRenderer(content:
        content()
            .frame(width: co ntentWidth)
            .padding(margin)
    )
    renderer.proposedSize = ProposedViewSize(width: a4Width, height: nil)

    let url = FileManager.default.temporaryDirectory.appendingPathComponent("summary.pdf")

    renderer.render { size, context in
        var box = CGRect(x: 0, y: 0, width: size.width, height: size.height)

        guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else {
            return
        }

        pdf.beginPDFPage(nil)
        context(pdf)
        pdf.endPDFPage()
        pdf.closePDF()
    }

    return url
}
