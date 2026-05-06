import SwiftUI

struct BackgroundView: View {
    let style: BackgroundStyle

    var body: some View {
        switch style {
        case .outerSpace:
            OuterSpaceBackground()
        }
    }
}
