import XCTest
import AppKit
import Bonsplit

#if canImport(cmux_DEV)
@testable import cmux_DEV
#elseif canImport(cmux)
@testable import cmux
#endif

/// Tests for the "Focus Pane Previous" (Up→Left fallback) and "Focus Pane Next" (Down→Right
/// fallback) navigation actions, and for the associated shortcut defaults.
@MainActor
final class PaneFocusFallbackNavigationTests: XCTestCase {

    // MARK: - movePaneFocusNext: Down→Right fallback

    /// In a pure left-right split there is no pane below either pane.
    /// movePaneFocusNext on the left pane should fall back to "right" and land on the right pane.
    func testFocusNextFallsBackToRightWhenNoPaneBelow() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let leftPanelId = workspace.focusedPanelId,
              let rightPanel = workspace.newTerminalSplit(from: leftPanelId, orientation: .horizontal) else {
            XCTFail("Expected a horizontal (left-right) split to succeed")
            return
        }

        // Focus the left pane explicitly.
        guard let leftPaneId = workspace.paneId(forPanelId: leftPanelId) else {
            XCTFail("Expected to resolve pane ID for left panel")
            return
        }
        workspace.bonsplitController.focusPane(leftPaneId)

        manager.movePaneFocusNext()

        XCTAssertEqual(
            workspace.focusedPanelId,
            rightPanel.id,
            "movePaneFocusNext on the left pane of a left-right split should move focus right (down fallback)"
        )
    }

    /// In a pure left-right split there is no pane below either pane.
    /// movePaneFocusNext on the right pane — there is no pane below OR to the right,
    /// so focus should cycle back to the first (left) pane.
    func testFocusNextCyclesFromLastToFirstInTwoPaneSplit() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let leftPanelId = workspace.focusedPanelId,
              let rightPanel = workspace.newTerminalSplit(from: leftPanelId, orientation: .horizontal) else {
            XCTFail("Expected a horizontal (left-right) split to succeed")
            return
        }

        guard let rightPaneId = workspace.paneId(forPanelId: rightPanel.id) else {
            XCTFail("Expected to resolve pane ID for right panel")
            return
        }
        workspace.bonsplitController.focusPane(rightPaneId)

        manager.movePaneFocusNext()

        XCTAssertEqual(
            workspace.focusedPanelId,
            leftPanelId,
            "movePaneFocusNext on the last pane of a left-right split should cycle back to the first pane"
        )
    }

    /// In a 3-pane row A|B|C, movePaneFocusNext from C should wrap back to A.
    func testFocusNextCyclesInThreePaneRow() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let panelAId = workspace.focusedPanelId,
              let panelB = workspace.newTerminalSplit(from: panelAId, orientation: .horizontal),
              let panelC = workspace.newTerminalSplit(from: panelB.id, orientation: .horizontal) else {
            XCTFail("Expected two horizontal splits to succeed")
            return
        }

        guard let paneCId = workspace.paneId(forPanelId: panelC.id) else {
            XCTFail("Expected to resolve pane ID for panel C")
            return
        }
        workspace.bonsplitController.focusPane(paneCId)

        manager.movePaneFocusNext()

        XCTAssertEqual(
            workspace.focusedPanelId,
            panelAId,
            "movePaneFocusNext from the last pane in a 3-pane row should wrap to the first pane"
        )
    }

    /// In a top-bottom split the pane below is reachable, so movePaneFocusNext on the top pane
    /// should move down without falling back to right.
    func testFocusNextGoesDownWhenPaneBelow() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let topPanelId = workspace.focusedPanelId,
              let bottomPanel = workspace.newTerminalSplit(from: topPanelId, orientation: .vertical) else {
            XCTFail("Expected a vertical (top-bottom) split to succeed")
            return
        }

        guard let topPaneId = workspace.paneId(forPanelId: topPanelId) else {
            XCTFail("Expected to resolve pane ID for top panel")
            return
        }
        workspace.bonsplitController.focusPane(topPaneId)

        manager.movePaneFocusNext()

        XCTAssertEqual(
            workspace.focusedPanelId,
            bottomPanel.id,
            "movePaneFocusNext on the top pane of a top-bottom split should move down directly"
        )
    }

    // MARK: - movePaneFocusPrevious: Up→Left fallback

    /// In a pure left-right split there is no pane above either pane.
    /// movePaneFocusPrevious on the right pane should fall back to "left" and land on the left pane.
    func testFocusPreviousFallsBackToLeftWhenNoPaneAbove() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let leftPanelId = workspace.focusedPanelId,
              let rightPanel = workspace.newTerminalSplit(from: leftPanelId, orientation: .horizontal) else {
            XCTFail("Expected a horizontal (left-right) split to succeed")
            return
        }

        guard let rightPaneId = workspace.paneId(forPanelId: rightPanel.id) else {
            XCTFail("Expected to resolve pane ID for right panel")
            return
        }
        workspace.bonsplitController.focusPane(rightPaneId)

        manager.movePaneFocusPrevious()

        XCTAssertEqual(
            workspace.focusedPanelId,
            leftPanelId,
            "movePaneFocusPrevious on the right pane of a left-right split should move focus left (up fallback)"
        )
    }

    /// In a top-bottom split the pane above is reachable, so movePaneFocusPrevious on the bottom
    /// pane should move up without falling back to left.
    func testFocusPreviousGoesUpWhenPaneAbove() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let topPanelId = workspace.focusedPanelId,
              let bottomPanel = workspace.newTerminalSplit(from: topPanelId, orientation: .vertical) else {
            XCTFail("Expected a vertical (top-bottom) split to succeed")
            return
        }

        guard let bottomPaneId = workspace.paneId(forPanelId: bottomPanel.id) else {
            XCTFail("Expected to resolve pane ID for bottom panel")
            return
        }
        workspace.bonsplitController.focusPane(bottomPaneId)

        manager.movePaneFocusPrevious()

        XCTAssertEqual(
            workspace.focusedPanelId,
            topPanelId,
            "movePaneFocusPrevious on the bottom pane of a top-bottom split should move up directly"
        )
    }

    /// In a pure left-right split there is no pane above either pane.
    /// movePaneFocusPrevious on the left pane — there is no pane above OR to the left,
    /// so focus should cycle to the last (right) pane.
    func testFocusPreviousCyclesFromFirstToLastInTwoPaneSplit() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let leftPanelId = workspace.focusedPanelId,
              let rightPanel = workspace.newTerminalSplit(from: leftPanelId, orientation: .horizontal) else {
            XCTFail("Expected a horizontal (left-right) split to succeed")
            return
        }

        guard let leftPaneId = workspace.paneId(forPanelId: leftPanelId) else {
            XCTFail("Expected to resolve pane ID for left panel")
            return
        }
        workspace.bonsplitController.focusPane(leftPaneId)

        manager.movePaneFocusPrevious()

        XCTAssertEqual(
            workspace.focusedPanelId,
            rightPanel.id,
            "movePaneFocusPrevious on the first pane of a left-right split should cycle to the last pane"
        )
    }

    /// In a 3-pane row A|B|C, movePaneFocusPrevious from A should wrap back to C.
    func testFocusPreviousCyclesInThreePaneRow() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let panelAId = workspace.focusedPanelId,
              let panelB = workspace.newTerminalSplit(from: panelAId, orientation: .horizontal),
              let panelC = workspace.newTerminalSplit(from: panelB.id, orientation: .horizontal) else {
            XCTFail("Expected two horizontal splits to succeed")
            return
        }

        guard let paneAId = workspace.paneId(forPanelId: panelAId) else {
            XCTFail("Expected to resolve pane ID for panel A")
            return
        }
        workspace.bonsplitController.focusPane(paneAId)

        manager.movePaneFocusPrevious()

        XCTAssertEqual(
            workspace.focusedPanelId,
            panelC.id,
            "movePaneFocusPrevious from the first pane in a 3-pane row should wrap to the last pane"
        )
    }

    /// In a single-pane workspace, movePaneFocusPrevious should leave focus unchanged
    /// (no panes to cycle to).
    func testFocusPreviousStaysInSinglePane() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let onlyPanelId = workspace.focusedPanelId else {
            XCTFail("Expected focused panel in new workspace")
            return
        }

        manager.movePaneFocusPrevious()

        XCTAssertEqual(
            workspace.focusedPanelId,
            onlyPanelId,
            "movePaneFocusPrevious in a single-pane workspace should leave focus unchanged"
        )
    }

    // MARK: - Nested split cycling (A / B | C)

    /// In a layout where A is on the left and B|C are stacked vertically on the right,
    /// movePaneFocusNext should cycle through all three: A→B→C→A.
    func testFocusNextVisitsAllPanesInNestedSplit() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let panelAId = workspace.focusedPanelId,
              let panelB = workspace.newTerminalSplit(from: panelAId, orientation: .horizontal),
              let panelC = workspace.newTerminalSplit(from: panelB.id, orientation: .vertical) else {
            XCTFail("Expected horizontal then vertical split to succeed")
            return
        }

        guard let paneAId = workspace.paneId(forPanelId: panelAId) else {
            XCTFail("Expected pane ID for panel A")
            return
        }
        workspace.bonsplitController.focusPane(paneAId)

        manager.movePaneFocusNext()
        XCTAssertEqual(workspace.focusedPanelId, panelB.id, "A → B")

        manager.movePaneFocusNext()
        XCTAssertEqual(workspace.focusedPanelId, panelC.id, "B → C")

        manager.movePaneFocusNext()
        XCTAssertEqual(workspace.focusedPanelId, panelAId, "C → A (wrap)")
    }

    /// In the same A / B | C layout, movePaneFocusPrevious should cycle C→B→A→C.
    func testFocusPreviousVisitsAllPanesInNestedSplit() {
        let manager = TabManager()
        guard let workspace = manager.selectedWorkspace,
              let panelAId = workspace.focusedPanelId,
              let panelB = workspace.newTerminalSplit(from: panelAId, orientation: .horizontal),
              let panelC = workspace.newTerminalSplit(from: panelB.id, orientation: .vertical) else {
            XCTFail("Expected horizontal then vertical split to succeed")
            return
        }

        guard let paneCId = workspace.paneId(forPanelId: panelC.id) else {
            XCTFail("Expected pane ID for panel C")
            return
        }
        workspace.bonsplitController.focusPane(paneCId)

        manager.movePaneFocusPrevious()
        XCTAssertEqual(workspace.focusedPanelId, panelB.id, "C → B")

        manager.movePaneFocusPrevious()
        XCTAssertEqual(workspace.focusedPanelId, panelAId, "B → A")

        manager.movePaneFocusPrevious()
        XCTAssertEqual(workspace.focusedPanelId, panelC.id, "A → C (wrap)")
    }
}

// MARK: - Default value assertions

final class WorkspacePresentationModeDefaultTests: XCTestCase {

    /// The workspace presentation mode default must be .minimal.
    func testWorkspacePresentationModeDefaultIsMinimal() {
        XCTAssertEqual(
            WorkspacePresentationModeSettings.defaultMode,
            .minimal,
            "WorkspacePresentationModeSettings.defaultMode must be .minimal"
        )
    }
}

// MARK: - Shortcut default assertions

final class FocusPreviousNextShortcutDefaultTests: XCTestCase {

    /// focusPrevious default shortcut must be Cmd+[
    func testFocusPreviousDefaultIsCmdBracketLeft() {
        let shortcut = KeyboardShortcutSettings.Action.focusPrevious.defaultShortcut
        XCTAssertEqual(shortcut.key, "[")
        XCTAssertTrue(shortcut.command)
        XCTAssertFalse(shortcut.shift)
        XCTAssertFalse(shortcut.option)
        XCTAssertFalse(shortcut.control)
    }

    /// focusNext default shortcut must be Cmd+]
    func testFocusNextDefaultIsCmdBracketRight() {
        let shortcut = KeyboardShortcutSettings.Action.focusNext.defaultShortcut
        XCTAssertEqual(shortcut.key, "]")
        XCTAssertTrue(shortcut.command)
        XCTAssertFalse(shortcut.shift)
        XCTAssertFalse(shortcut.option)
        XCTAssertFalse(shortcut.control)
    }

    /// browserBack default must be Cmd+Left arrow (not Cmd+[)
    func testBrowserBackDefaultIsCmdLeftArrow() {
        let shortcut = KeyboardShortcutSettings.Action.browserBack.defaultShortcut
        XCTAssertEqual(shortcut.key, "←")
        XCTAssertTrue(shortcut.command)
        XCTAssertFalse(shortcut.shift)
        XCTAssertFalse(shortcut.option)
        XCTAssertFalse(shortcut.control)
    }

    /// browserForward default must be Cmd+Right arrow (not Cmd+])
    func testBrowserForwardDefaultIsCmdRightArrow() {
        let shortcut = KeyboardShortcutSettings.Action.browserForward.defaultShortcut
        XCTAssertEqual(shortcut.key, "→")
        XCTAssertTrue(shortcut.command)
        XCTAssertFalse(shortcut.shift)
        XCTAssertFalse(shortcut.option)
        XCTAssertFalse(shortcut.control)
    }

    /// pinWorkspace default must be Cmd+Option+O
    func testPinWorkspaceDefaultIsCmdOptionO() {
        let shortcut = KeyboardShortcutSettings.Action.pinWorkspace.defaultShortcut
        XCTAssertEqual(shortcut.key, "o")
        XCTAssertTrue(shortcut.command)
        XCTAssertFalse(shortcut.shift)
        XCTAssertTrue(shortcut.option)
        XCTAssertFalse(shortcut.control)
    }
}
