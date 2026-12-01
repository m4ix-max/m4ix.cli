import AppKit
import CoreText
import SwiftUI

/// Colour, type, shape and motion for this macOS utility.
///
/// Type is Newsreader and Chivo Mono, bundled in Resources/Fonts under the
/// SIL Open Font License; Georgia and the system monospace stand in if the
/// files cannot be loaded. Sizes, radii and durations are roles, so a view
/// cannot set a value off the scale.
enum HostTheme {
    // MARK: Colour

    // m4ix's own palette, sampled from the Erosion direction behind
    // m4ix.com: a cool ink on white, with the signal cleared out of it. The
    // only colours in the interface are the providers' own marks.
    private static let solidInk = nsColor(0x101012)
    private static let solidWhite = nsColor(0xFFFFFF)
    /// Text on ink: the dark appearance and the terminal, a breath below
    /// white so long output does not glare.
    private static let solidPaper = nsColor(0xF2F2F3)

    // Surface, text and line roles. In dark appearance the inverse tokens
    // become the default chrome, while the terminal stays ink on paper.
    // Text and lines take a stronger value under Increase Contrast.
    static let nsInk = adaptive(light: solidInk, dark: solidPaper)
    static let nsPaper = adaptive(light: solidWhite, dark: solidInk)
    /// The sidebar sits one step below the content, so the work leads.
    static let nsSidebar = adaptive(light: nsColor(0xF4F4F5), dark: nsColor(0x0A0A0B))
    /// Overlays sit one step above it; on white, they keep white.
    static let nsRaised = adaptive(light: solidWhite, dark: nsColor(0x1A1A1D))
    static let nsPaperDeep = adaptive(light: nsColor(0xEAEAEC), dark: nsColor(0x26262A))
    static let nsCharcoal = solidInk
    static let graphiteShades = Shades(light: nsColor(0x55565A), dark: nsColor(0x93949A),
                                       lightHigh: nsColor(0x2F3034), darkHigh: nsColor(0xC3C4C8))
    static let nsGraphite = graphiteShades.color
    static let nsAsh = nsColor(0x93949A)
    /// What needs you is marked by inversion: a solid block of ink, which
    /// turns pale in dark appearance. Nothing else is drawn solid.
    static let nsSignal = nsInk
    /// Marks and text drawn on the signal invert with it.
    static let nsOnSignal = nsPaper
    /// Running text in chat, a step below ink: about 10:1 against paper
    /// rather than 19:1, so long replies do not glare. Bold and headings
    /// keep ink and stand out from it. Increase Contrast restores ink.
    static let readingShades = Shades(light: nsColor(0x3E3F44), dark: nsColor(0xC3C4C8),
                                      lightHigh: solidInk, darkHigh: solidPaper)
    static let nsReading = readingShades.color

    static let inkNS = nsInk
    static let paperNS = nsPaper
    static let signalNS = nsSignal

    static let ink = Color(nsColor: nsInk)
    static let paper = Color(nsColor: nsPaper)
    static let sidebar = Color(nsColor: nsSidebar)
    static let raised = Color(nsColor: nsRaised)
    static let paperDeep = Color(nsColor: nsPaperDeep)
    static let charcoal = Color(nsColor: nsCharcoal)
    static let graphite = Color(nsColor: nsGraphite)
    static let ash = Color(nsColor: nsAsh)
    static let signal = Color(nsColor: nsSignal)
    static let onSignal = Color(nsColor: nsOnSignal)
    static let reading = Color(nsColor: nsReading)

    /// Each provider's name and mark in chat. The light values are deeper
    /// so the 12-point name still reads on paper.
    static let claude = Color(nsColor: adaptive(light: nsColor(0xB5532F), dark: nsColor(0xD97757)))
    static let codex = Color(nsColor: adaptive(light: nsColor(0x0E7480), dark: nsColor(0x56C2C9)))
    static let hermes = Color(nsColor: adaptive(light: nsColor(0x7149B8), dark: nsColor(0x9E84E6)))

    /// The semantic hairlines in the source tokens use 8-bit alpha values.
    static let borderShades = Shades(
        light: nsColor(0x101012, alpha: 0x3D), dark: nsColor(0xF2F2F3, alpha: 0x47),
        lightHigh: nsColor(0x101012, alpha: 0x99), darkHigh: nsColor(0xF2F2F3, alpha: 0xA3)
    )
    /// Erosion draws its quiet lines in ink at a tenth.
    static let borderSubtleShades = Shades(
        light: nsColor(0x101012, alpha: 0x1A), dark: nsColor(0xF2F2F3, alpha: 0x1F),
        lightHigh: nsColor(0x101012, alpha: 0x5C), darkHigh: nsColor(0xF2F2F3, alpha: 0x66)
    )
    static let nsBorder = borderShades.color
    static let nsBorderSubtle = borderSubtleShades.color
    static let nsBorderInverse = nsColor(0xF2F2F3, alpha: 0x52)
    static let border = Color(nsColor: nsBorder)
    static let borderSubtle = Color(nsColor: nsBorderSubtle)
    static let borderInverse = Color(nsColor: nsBorderInverse)

    static let terminalBackground = solidInk
    static let terminalForeground = solidPaper

    // MARK: Shape

    /// The conversation column: about 100 characters of chat text a line.
    static let readingWidth: CGFloat = 760
    static let spacing8: CGFloat = 8
    static let spacing16: CGFloat = 16
    static let spacing24: CGFloat = 24
    static let spacing32: CGFloat = 32
    static let hairlineWidth: CGFloat = 1
    /// The toolbar and the sidebar header share one height.
    static let barHeight: CGFloat = 56
    /// Buttons, chips and rows.
    static let controlRadius: CGFloat = 4
    /// Fields, the composer and panels.
    static let fieldRadius: CGFloat = 8
    /// Overlays, such as the switcher.
    static let overlayRadius: CGFloat = 12

    // MARK: Motion

    /// Linear's timing: a highlight lands at once and fades out over
    /// 150 ms, a press lands at once, and a row that moves takes 250 ms.
    /// Nothing else in the interface animates.
    enum Motion {
        static let highlightFadeOut: Double = 0.15
        static let move: Double = 0.25
    }

    // MARK: Type

    /// Newsreader runs on four sizes: meta lines, rows and body, names, and
    /// display titles.
    enum Serif: CGFloat { case small = 12, body = 15, name = 18, display = 24 }
    /// Chivo Mono runs on two, and never below 10.
    enum Label: CGFloat { case small = 10, large = 12 }
    /// The system face carries chat, the composer and captions.
    enum Prose: CGFloat { case caption = 11, body = 14 }
    /// SF Symbols sit beside text or in the toolbar.
    enum Icon: CGFloat { case inline = 12, toolbar = 15 }

    static func serif(_ size: Serif) -> Font {
        Font(serifNS(size) as CTFont)
    }

    /// Newsreader's optical size follows the point size, so sidebar lines and
    /// titles each get the cut drawn for them.
    static func serifNS(_ size: Serif) -> NSFont {
        let points = size.rawValue
        return bundledFont("Newsreader", size: points, axes: ["wght": 400, "opsz": min(max(points, 6), 72)])
            ?? NSFont(name: "Georgia", size: points)
            ?? .systemFont(ofSize: points)
    }

    /// Chivo Mono has lowercase letters, so label text must be written in
    /// capitals or uppercased where it is set.
    static func utility(_ size: Label, medium: Bool = false) -> Font {
        Font(utilityNS(size, medium: medium) as CTFont)
    }

    static func utilityNS(_ size: Label, medium: Bool = false) -> NSFont {
        bundledFont("ChivoMono", size: size.rawValue, axes: ["wght": medium ? 500 : 400])
            ?? .monospacedSystemFont(ofSize: size.rawValue, weight: medium ? .medium : .regular)
    }

    static func prose(_ size: Prose, weight: Font.Weight = .regular) -> Font {
        .system(size: size.rawValue, weight: weight)
    }

    static func proseNS(_ size: Prose) -> NSFont {
        .systemFont(ofSize: size.rawValue)
    }

    static func icon(_ size: Icon, weight: Font.Weight = .regular) -> Font {
        .system(size: size.rawValue, weight: weight)
    }

    /// Both faces are variable fonts. Chivo Mono's named weights carry no
    /// PostScript names, so weight and optical size are set on the axes.
    private static func bundledFont(_ name: String, size: CGFloat, axes: [String: CGFloat]) -> NSFont? {
        guard let face = bundledFaces[name] else { return nil }
        var variation: [NSNumber: NSNumber] = [:]
        for (tag, value) in axes {
            let code = tag.unicodeScalars.reduce(UInt32(0)) { $0 << 8 | $1.value }
            variation[NSNumber(value: code)] = NSNumber(value: Double(value))
        }
        let descriptor = CTFontDescriptorCreateCopyWithAttributes(
            face, [kCTFontVariationAttribute: variation] as CFDictionary)
        return CTFontCreateWithFontDescriptor(descriptor, size, nil) as NSFont
    }

    /// Registered for this process only, so the faces never reach the user's
    /// font list.
    private static let bundledFaces: [String: CTFontDescriptor] = {
        var faces: [String: CTFontDescriptor] = [:]
        for name in ["Newsreader", "ChivoMono"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts")
                // SwiftPM places resources in a sibling bundle when running `swift run`.
                ?? Bundle.module.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts") else { continue }
            _ = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            if let descriptor = (CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor])?.first {
                faces[name] = descriptor
            }
        }
        return faces
    }()

    private static func nsColor(_ hex: Int, alpha: Int = 0xFF) -> NSColor {
        NSColor(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: CGFloat(alpha) / 255
        )
    }

    private static func adaptive(light: NSColor, dark: NSColor) -> NSColor {
        Shades(light: light, dark: dark, lightHigh: light, darkHigh: dark).color
    }

    /// One role's values in light and dark, each with the stronger value
    /// used when Increase Contrast is on.
    struct Shades {
        let light: NSColor, dark: NSColor, lightHigh: NSColor, darkHigh: NSColor

        func resolve(dark isDark: Bool, highContrast: Bool) -> NSColor {
            switch (isDark, highContrast) {
            case (true, true): return darkHigh
            case (true, false): return dark
            case (false, true): return lightHigh
            case (false, false): return light
            }
        }

        /// The system names a high-contrast appearance when Increase
        /// Contrast is on; the workspace flag says the same thing for an
        /// appearance that does not carry it.
        var color: NSColor {
            NSColor(name: nil) { appearance in
                let match = appearance.bestMatch(from: [.aqua, .darkAqua, .accessibilityHighContrastAqua,
                                                        .accessibilityHighContrastDarkAqua])
                let isDark = match == .darkAqua || match == .accessibilityHighContrastDarkAqua
                let high = match == .accessibilityHighContrastAqua || match == .accessibilityHighContrastDarkAqua
                    || NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
                return resolve(dark: isDark, highContrast: high)
            }
        }
    }
}

/// A restrained hover and press response for the app's custom chrome buttons.
/// Native controls keep their platform appearance; plain buttons use this style
/// so pointer affordance remains visible without changing the palette.
struct HoverButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    /// A highlight lands at once and fades when it leaves.
    static func transition(toward highlighted: Bool) -> Animation? {
        highlighted ? nil : .easeOut(duration: HostTheme.Motion.highlightFadeOut)
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay {
                RoundedRectangle(cornerRadius: HostTheme.controlRadius)
                    .fill(HostTheme.ink.opacity(configuration.isPressed ? 0.10 : (isHovered ? 0.055 : 0)))
                    .allowsHitTesting(false)
            }
            .opacity(isEnabled ? 1 : 0.48)
            .contentShape(RoundedRectangle(cornerRadius: HostTheme.controlRadius))
            .onHover { isHovered = $0 }
            .animation(Self.transition(toward: isHovered), value: isHovered)
            .animation(Self.transition(toward: configuration.isPressed), value: configuration.isPressed)
    }
}
