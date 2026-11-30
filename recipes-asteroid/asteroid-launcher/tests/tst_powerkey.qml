import QtQuick
import QtTest
import org.nemomobile.lipstick
import "desktop.js" as Desktop

// What the power button does on each page, with the real compositor.qml
Item {
    id: root
    width: 450
    height: 450

    // The launcher's context properties
    property QtObject shutdownScreen: QtObject { property bool windowVisible: false }
    property QtObject bluetoothAgent: QtObject { property bool windowVisible: false }
    property QtObject lipstickSettings: QtObject { property bool lockscreenVisible: false }
    property QtObject firstRun: QtObject {
        property bool active: false
        function isFirstRun() { return active }
    }
    property var panels
    property Item comp
    property Item gestures

    Component {
        id: windowComponent
        Item {
            property int windowId
            property string category
            property var userData
            property bool overridesSystemGestures: false
            property int swipes: 0
            function takeFocus() { }
            function swipeRight() { swipes++ }
        }
    }

    Loader {
        id: loader
        anchors.fill: parent
        source: "compositor.qml"
    }

    function find(item, test) {
        if (test(item))
            return item
        for (var i = 0; i < item.data.length; i++) {
            var child = item.data[i]
            if (child && child.data !== undefined) {
                var found = find(child, test)
                if (found)
                    return found
            }
        }
        return null
    }

    TestCase {
        name: "PowerKey"
        when: windowShown

        property int nextId: 0

        function open(properties) {
            var w = windowComponent.createObject(root, Object.assign({ windowId: ++nextId }, properties))
            comp.windowAdded(w)
            wait(120)
            Lipstick.compositor.closed = []
            return w
        }
        // The answer mce gets
        function press() {
            var request = { accepted: false }
            comp.homeRequested(request)
            return request.accepted
        }
        function atWatchface() {
            return panels.currentHorizontalPos === 0 && panels.currentVerticalPos === 0
                   && panels.contentX === 0 && panels.contentY === 0
        }
        function closed() { return Lipstick.compositor.closed.join(",") }

        function initTestCase() {
            panels = Desktop.panelsGrid
            comp = find(loader.item, i => i.homeRequested !== undefined)
            gestures = find(loader.item, i => i.swipeThreshold !== undefined)
            verify(panels && comp && gestures)
        }
        function init() {
            shutdownScreen.windowVisible = bluetoothAgent.windowVisible = firstRun.active = false
            Lipstick.compositor.closed = []
            panels.moveTo(0, 0)
            compare(comp.homeActive, true)
            wait(0)
        }

        function test_watchface() {
            compare(press(), false)
            verify(atWatchface())
        }

        function test_panels_data() {
            return [
                { tag: "launcher", x: 0, y: 1 },
                { tag: "quick settings", x: 0, y: -1 },
                { tag: "today", x: 1, y: 0 },
                { tag: "notifications", x: -1, y: 0 },
                { tag: "second notification", x: -2, y: 0 },
                { tag: "notification actions", x: -1, y: 1 }
            ]
        }
        function test_panels(data) {
            panels.moveTo(data.x, data.y)
            compare(press(), true)
            verify(atWatchface())
            compare(press(), false)
        }

        function test_app() {
            var w = open()
            compare(press(), true)
            compare(closed(), "" + w.windowId)
            tryVerify(() => atWatchface() && comp.homeActive)
            compare(press(), false)
            tryCompare(gestures, "active", false)
            comp.windowRemoved(w)
        }
        function test_app_from_launcher() {
            panels.moveTo(0, 1)
            var w = open()
            compare(press(), true)
            verify(atWatchface())
            compare(press(), false)
            comp.windowRemoved(w)
        }
        function test_app_with_own_gestures() {
            var w = open({ overridesSystemGestures: true })
            compare(press(), true)
            compare(closed(), "" + w.windowId)
            compare(w.swipes, 0)
            verify(atWatchface())
            comp.windowRemoved(w)
        }
        function test_app_that_does_not_end() {
            var w = open()
            compare(press(), true)
            wait(300)
            // Its window stays, but is no longer the topmost
            compare(comp.homeActive, true)
            compare(press(), false)
            comp.windowRemoved(w)
        }
        function test_next_app_after_button() {
            var w = open()
            press()
            wait(300)
            comp.windowRemoved(w)
            w = open()
            tryVerify(() => gestures.value === 0)
            compare(comp.homeActive, false)
            compare(press(), true)
            comp.windowRemoved(w)
        }
        function test_dialog_window() {
            // Not a page of its own: the home screen is below
            var w = open({ category: "dialog" })
            compare(press(), false)
            comp.windowRemoved(w)
        }

        function test_modal_data() {
            return [
                { tag: "pairing", set: () => bluetoothAgent.windowVisible = true },
                { tag: "shutdown", set: () => shutdownScreen.windowVisible = true },
                { tag: "first run", set: () => firstRun.active = true }
            ]
        }
        function test_modal(data) {
            var w = open()
            data.set()
            compare(press(), false)
            compare(closed(), "")
            compare(comp.homeActive, false)
            comp.windowRemoved(w)
            panels.moveTo(0, 1)
            compare(press(), false)
            compare(panels.currentVerticalPos, 1)
        }

        function test_panel_in_motion() {
            panels.moveTo(0, 0)
            panels.swipeMoved(false, -300)
            panels.swipeReleased(false, -20, false)
            compare(panels.currentVerticalPos, 1)
            compare(press(), true)
            wait(200)
            verify(atWatchface())
        }

        function test_back_button_unchanged() {
            var w = open()
            keyClick(Qt.Key_F20)
            compare(closed(), "" + w.windowId)
            compare(panels.currentVerticalPos, 1)
            comp.windowRemoved(w)
            w = open({ overridesSystemGestures: true })
            keyClick(Qt.Key_F20)
            compare(w.swipes, 1)
            compare(comp.homeActive, false)
            comp.windowRemoved(w)
            panels.moveTo(0, 1)
            keyClick(Qt.Key_F20)
            verify(atWatchface())
        }
    }
}
