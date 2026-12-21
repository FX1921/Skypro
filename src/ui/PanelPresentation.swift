import CoreGraphics
import Foundation
#if RUST_PANEL
import SkyproPanel
#endif

// Only pass values across the language boundary. AppKit owns all screen queries.
enum PanelPresentation {
    #if RUST_PANEL
    private static func box(_ r: NSRect) -> PanelRect {
        PanelRect(x: r.minX, y: r.minY, w: r.width, h: r.height)
    }
    #else
    private static let edgeMargin: CGFloat = 10
    private static let barGap: CGFloat = 6
    #endif

    static func anchor(button: NSRect, visible: NSRect, full: NSRect,
                       width: CGFloat, height: CGFloat) -> NSRect? {
        #if RUST_PANEL
        var frame = PanelRect()
        guard panel_anchor(box(button), box(visible), box(full), width, height, &frame) else { return nil }
        return NSRect(x: frame.x, y: frame.y, width: frame.w, height: frame.h)
        #else
        // Ignore uninitialized status-item frames before menu bar layout.
        guard button.width >= 8, button.height >= 8,
              button.maxY >= visible.maxY - 4, button.minY >= visible.maxY - 64,
              button.minX >= full.minX, button.maxX <= full.maxX + 4 else { return nil }
        var x = button.midX - width * 0.5
        if x + width > visible.maxX - edgeMargin {
            x = visible.maxX - width - edgeMargin
        }
        x = max(x, visible.minX + edgeMargin)
        let top = min(button.minY, visible.maxY) - barGap
        let y = max(visible.minY + edgeMargin, top - height)
        return NSRect(x: round(x), y: round(y), width: width, height: height)
        #endif
    }

    static func corner(visible: NSRect, width: CGFloat, height: CGFloat) -> NSRect {
        #if RUST_PANEL
        let frame = panel_corner(box(visible), width, height)
        return NSRect(x: frame.x, y: frame.y, width: frame.w, height: frame.h)
        #else
        return NSRect(x: round(visible.maxX - width - edgeMargin),
                      y: round(visible.maxY - height - barGap), width: width, height: height)
        #endif
    }

    static func shouldRefreshBadge(visible: Bool, forced: Bool, observing: Bool) -> Bool {
        #if RUST_PANEL
        return panel_refresh_badge(visible, forced, observing)
        #else
        return true
        #endif
    }
}
