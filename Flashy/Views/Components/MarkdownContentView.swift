import SwiftUI

struct MarkdownContentView: View {
    let content: String
    var font: Font = .body
    var foregroundColor: Color = .primary

    var body: some View {
        Text(attributedString)
            .font(font)
            .foregroundStyle(foregroundColor)
    }

    private var attributedString: AttributedString {
        do {
            var attributedString = try AttributedString(markdown: content, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))
            attributedString.foregroundColor = UIColor(foregroundColor)
            return attributedString
        } catch {
            return AttributedString(content)
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 20) {
        MarkdownContentView(content: "**Bold** and *italic* text")

        MarkdownContentView(content: "This is `inline code` example")

        MarkdownContentView(
            content: "Custom styling",
            font: .title,
            foregroundColor: .blue
        )
    }
    .padding()
}
