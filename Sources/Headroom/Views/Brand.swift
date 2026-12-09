import SwiftUI

/// Headroom's palette and logo. Keep in sync with branding/icon.svg and site/index.html.
enum Brand {
    static let cobalt = Color(hex: 0x2340FF)
    static let cobaltDeep = Color(hex: 0x1A2FD6)
    static let lime = Color(hex: 0xD4FF3A)
    static let ink = Color(hex: 0x0B0D12)

    // Status colours for "% left".
    static let plenty = Color(hex: 0x1FB864)
    static let mid = Color(hex: 0xF5A524)
    static let low = Color(hex: 0xF04438)
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

/// The mark: three level bars under a lime ceiling. The gap above them is the headroom.
struct LogoMark: View {
    var size: CGFloat = 20

    var body: some View {
        let u = size / 1024
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 230 * u, style: .continuous)
                .fill(LinearGradient(colors: [Brand.cobalt, Brand.cobaltDeep], startPoint: .top, endPoint: .bottom))
            Capsule().fill(Brand.lime)
                .frame(width: 560 * u, height: 44 * u)
                .offset(x: 232 * u, y: 262 * u)
            ForEach(Array([300.0, 430.0, 220.0].enumerated()), id: \.offset) { i, h in
                RoundedRectangle(cornerRadius: 40 * u, style: .continuous).fill(.white)
                    .frame(width: 128 * u, height: h * u)
                    .offset(x: (232 + Double(i) * 216) * u, y: (792 - h) * u)
            }
        }
        .frame(width: size, height: size)
    }
}

struct Wordmark: View {
    var size: CGFloat = 22
    var body: some View {
        HStack(spacing: size * 0.35) {
            LogoMark(size: size)
            Text("Headroom")
                .font(.system(size: size * 0.82, weight: .heavy, design: .rounded))
                .tracking(-0.3)
        }
    }
}
