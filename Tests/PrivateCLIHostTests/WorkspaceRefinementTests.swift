import AppKit
import SwiftUI
import XCTest
@testable import PrivateCLIHost

@MainActor
final class WorkspaceRefinementTests: XCTestCase {
    func testComposerFocusSurvivesAttachingToWindowAndDoesNotStealItBack() async throws {
        let text = PromptTextView(frame: NSRect(x: 0, y: 0, width: 400, height: 80))
        text.focusWhenAttached()
        try await Task.sleep(nanoseconds: 30_000_000)
        XCTAssertTrue(text.wantsPromptFocus)
        let window = NSWindow(contentRect: text.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = text
        defer { window.orderOut(nil) }
        try await Task.sleep(nanoseconds: 30_000_000)
        XCTAssertTrue(window.firstResponder === text)
        XCTAssertFalse(text.wantsPromptFocus)
        let terminal = NSView()
        text.addSubview(terminal)
        window.makeFirstResponder(nil)
        text.string = "Draft while a question is open"
        try await Task.sleep(nanoseconds: 30_000_000)
        XCTAssertFalse(window.firstResponder === text)
    }

    func testBundledFacesLoadWithTheirWeightsAndOpticalSizes() throws {
        // Core Text reports only the axes moved off their defaults, so start
        // from each axis's default value.
        func axes(_ font: NSFont) -> [String: Double] {
            var values: [UInt32: Double] = [:]
            for axis in CTFontCopyVariationAxes(font as CTFont) as? [[String: Any]] ?? [] {
                if let id = axis[kCTFontVariationAxisIdentifierKey as String] as? NSNumber,
                   let value = axis[kCTFontVariationAxisDefaultValueKey as String] as? NSNumber {
                    values[id.uint32Value] = value.doubleValue
                }
            }
            for (key, value) in CTFontCopyVariation(font as CTFont) as? [NSNumber: NSNumber] ?? [:] {
                values[key.uint32Value] = value.doubleValue
            }
            return Dictionary(uniqueKeysWithValues: values.map { code, value in
                (String(bytes: [24, 16, 8, 0].map { UInt8((code >> $0) & 0xFF) }, encoding: .ascii) ?? "?", value)
            })
        }
        let title = HostTheme.serifNS(.display)
        let sidebar = HostTheme.serifNS(.small)
        XCTAssertEqual(title.familyName, "Newsreader")
        XCTAssertEqual(axes(title)["opsz"], 24)
        XCTAssertEqual(axes(sidebar)["opsz"], 12)
        XCTAssertEqual(axes(title)["wght"], 400)

        let label = HostTheme.utilityNS(.small)
        let control = HostTheme.utilityNS(.large, medium: true)
        XCTAssertEqual(label.familyName, "Chivo Mono")
        XCTAssertEqual(axes(label)["wght"], 400)
        XCTAssertEqual(axes(control)["wght"], 500)
    }

    func testOnlyADraftFromTheLastDayAsksForReview() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func draft(_ age: TimeInterval) -> RecoveryDraft {
            RecoveryDraft(id: UUID(), project: "/work/Atlas", provider: "claude", profileID: "default", text: "Unsent",
                          images: [], updatedAt: now.addingTimeInterval(-age), deliveryUnconfirmed: false, kind: "Message")
        }
        let drafts = [draft(60), draft(86_400 * 30), draft(3_600)]
        XCTAssertEqual(drafts.saved(since: now.addingTimeInterval(-86_400)).map(\.id), [drafts[0].id, drafts[2].id])
        XCTAssertTrue([draft(86_400 * 2)].saved(since: now.addingTimeInterval(-86_400)).isEmpty,
                      "A draft from last week waits in More without a banner")
    }

    func testHighlightsLandAtOnceAndFadeOverAHundredAndFiftyMilliseconds() {
        XCTAssertNil(HoverButtonStyle.transition(toward: true), "Hover and press land at once")
        XCTAssertEqual(HoverButtonStyle.transition(toward: false), .easeOut(duration: 0.15))
    }

    func testIncreaseContrastStrengthensTextAndLines() throws {
        // AppKit cannot build a high-contrast appearance on request, so the
        // roles' own values are checked, and the appearance only for paper.
        func resolved(_ color: NSColor, in name: NSAppearance.Name) throws -> NSColor {
            var result = color
            try XCTUnwrap(NSAppearance(named: name)).performAsCurrentDrawingAppearance {
                result = color.usingColorSpace(.sRGB) ?? color
            }
            return result
        }
        func srgb(_ color: NSColor) -> NSColor { color.usingColorSpace(.sRGB) ?? color }
        func luminance(_ c: NSColor) -> Double {
            func channel(_ v: CGFloat) -> Double {
                let v = Double(v); return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * channel(c.redComponent) + 0.7152 * channel(c.greenComponent) + 0.0722 * channel(c.blueComponent)
        }
        func contrast(_ a: NSColor, _ b: NSColor) -> Double {
            let (x, y) = (luminance(a), luminance(b)); return (max(x, y) + 0.05) / (min(x, y) + 0.05)
        }
        for (dark, name) in [(false, NSAppearance.Name.aqua), (true, .darkAqua)] {
            let paper = try resolved(HostTheme.nsPaper, in: name)
            for text in [HostTheme.graphiteShades, HostTheme.readingShades] {
                XCTAssertGreaterThan(contrast(srgb(text.resolve(dark: dark, highContrast: true)), paper),
                                     contrast(srgb(text.resolve(dark: dark, highContrast: false)), paper), "\(name)")
            }
            for line in [HostTheme.borderShades, HostTheme.borderSubtleShades] {
                XCTAssertGreaterThan(line.resolve(dark: dark, highContrast: true).alphaComponent,
                                     line.resolve(dark: dark, highContrast: false).alphaComponent, "\(name)")
            }
            XCTAssertEqual(srgb(try resolved(HostTheme.nsGraphite, in: name)),
                           srgb(HostTheme.graphiteShades.resolve(dark: dark,
                                highContrast: NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast)),
                           "The live colour follows the role's table (\(name))")
        }
        XCTAssertNotEqual(try resolved(HostTheme.nsSidebar, in: .aqua), try resolved(HostTheme.nsPaper, in: .aqua),
                          "The sidebar sits a step below the content")
    }

    func testComposerRendersDraftAndTerminalQuestionAtNarrowWidth() async throws {
        let suite = "m4ix.cli.composer." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let dictation = Dictation(preferences: defaults, bundle: Bundle(for: Self.self))
        for blocked in [false, true] {
            let view = NSHostingView(rootView: PromptComposer(
                text: .constant("A draft stays here while I answer a question."), images: .constant([]),
                mode: blocked ? .blocked : .send, agentName: "Codex", projectName: "Motion",
                dictation: dictation, dictationTarget: "draft",
                onSubmit: { _, _ in false }))
            view.frame = NSRect(x: 0, y: 0, width: 640, height: 200)
            let window = NSWindow(contentRect: view.frame, styleMask: [.titled], backing: .buffered, defer: false)
            window.contentView = view
            window.orderFront(nil)
            try await Task.sleep(nanoseconds: 100_000_000)
            view.layoutSubtreeIfNeeded()
            let image = try XCTUnwrap(view.bitmapImageRepForCachingDisplay(in: view.bounds))
            view.cacheDisplay(in: view.bounds, to: image)
            if let output = ProcessInfo.processInfo.environment["M4IX_UI_PREVIEW_DIR"] {
                let file = URL(fileURLWithPath: output).appendingPathComponent("composer-\(blocked ? "question" : "draft").png")
                try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
                try XCTUnwrap(image.representation(using: .png, properties: [:])).write(to: file)
            }
            window.orderOut(nil)
        }
    }
}
