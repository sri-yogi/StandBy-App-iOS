import SwiftUI

enum AppFont: String {
    case geistRegular = "Geist-Regular"
    case geistMono = "GeistMono-Regular"
    case pixcel = "Pixcel"
    case ndot = "NDot"
    case slime = "Slime"
    case nstyle = "nstyle4"
}

extension Font {
    static func app(_ font: AppFont, size: CGFloat) -> Font {
        .custom(font.rawValue, size: size)
    }
}
