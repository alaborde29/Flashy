import UIKit

enum HapticManager {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }

    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    static func cardFlip() {
        impact(.light)
    }

    static func cardSwipe() {
        impact(.medium)
    }

    static func studyComplete() {
        notification(.success)
    }
    
    static func success() {
        notification(.success)
    }

    static func error() {
        notification(.error)
    }
}
