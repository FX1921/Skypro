import CoreGraphics
import Foundation

@main @MainActor
struct PanelTest {
    static func main() {
        let versions = [
            "v0.0.4", " v1.0.0-beta2 ", "v0..4", "1.2.0.0", "", "V2.04", "1.2.3.4+5",
            "0.0.9", "0.9.20", "V0.01.2-x", "3.0.11", "01.002.000", "+1.5", "8.X", "2.1.4",
            "\t\rV0.0.4\n", "中.0.1", "V\u{301}.0.1", "v0.7-\u{301}rc", "+7", "1\0v.0.5",
            "9223372036854775808", "0.-4.1", "1.1.9", "..1", "v", "  ", "\u{200b}V4.9",
            "V0.0.4-alpha", "0.0.4.0", "0.0.0..1", "０.9", "1.0+6", "vv1", "1.\u{301}2",
            "\u{b}V7.0\u{c}", "9223372036854775807", "1.0.0-rc-1", String(repeating: "1.", count: 100)
        ]
        precondition(AppVersion.normalized(" v1.2-rc ") == "1.2")
        precondition(AppVersion.isNewer("V0.10-beta", than: "0.2"))
        precondition(!AppVersion.isNewer("1.2.0", than: "1.2"))
        for tag in versions {
            print(AppVersion.normalized(tag).debugDescription)
            print(versions.map { AppVersion.isNewer(tag, than: $0) ? "1" : "0" }.joined())
        }

        let languages: [([String], ResolvedLanguage)] = [
            ([], .en), (["fr", "ZH-HK", "en"], .zh), (["en-us", "zh"], .en),
            (["zh\u{301}", "en"], .en), (["e", "z", "中文", "zh"], .zh)
        ]
        for (codes, expected) in languages {
            precondition(L10n.detectSystemLanguage(in: codes) == expected)
        }
        let l = L10n.shared
        var changes = 0
        l.onChanged = { changes += 1 }
        l.setLanguage(.auto)
        let initial = changes
        for choice in [AppLanguageSetting.en, .en, .zh, .auto] {
            l.setLanguage(choice)
            print(l.setting.rawValue, l.lang, l.systemAutoLabel, changes - initial)
        }
        precondition(changes - initial == 3)
        #if RUST_PANEL
        let label = l.systemAutoLabel
        l.refreshSystemLanguage()
        precondition(l.systemAutoLabel == label && changes - initial == 3)
        #endif

        for i in 0..<3000 {
            let x = i % 3 == 0 ? -1512.0 : 0.0
            let visible = NSRect(x: x, y: 23, width: 1512, height: 913)
            let screen = NSRect(x: x, y: 0, width: 1512, height: 960)
            let button = NSRect(x: x + Double((i * 137) % 1521) + 0.5,
                                y: i % 13 == 1 ? 0 : 936, width: i % 31 == 0 ? 6 : 22, height: 24)
            let h = Double(140 + i % 900)
            let anchor = PanelPresentation.anchor(button: button, visible: visible, full: screen,
                                                  width: 356, height: h)
            let fallback = PanelPresentation.corner(visible: visible, width: 356, height: h)
            print(i, anchor?.debugDescription ?? "-", fallback.debugDescription)
        }

        for visible in [true, false] {
            for forced in [true, false] {
                for observing in [true, false] {
                    let refresh = PanelPresentation.shouldRefreshBadge(
                        visible: visible, forced: forced, observing: observing)
                    #if RUST_PANEL
                    precondition(refresh == (visible || forced || !observing))
                    #else
                    precondition(refresh)
                    #endif
                }
            }
        }
    }
}
