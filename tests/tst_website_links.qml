import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "ELKlockWebsiteLinks"
    width: 360
    height: 280
    visible: true
    when: windowShown

    SignalSpy {
        id: openSpy
        signalName: "openRequested"
    }

    function init() {
        const component = Qt.createComponent("../package/contents/ui/WebsiteLinks.qml");
        verify(component.status === Component.Ready, component.errorString());
        openSpy.target = createTemporaryObject(component, testCase, { width: 360, y: 200 });
        verify(openSpy.valid);
        openSpy.clear();
        waitForPolish(openSpy.target);
    }

    function test_buttons() {
        mouseClick(findChild(openSpy.target, "websiteButton"));
        mouseClick(findChild(openSpy.target, "questsButton"));
        compare(findChild(openSpy.target, "sourceButton"), null);
        compare(openSpy.count, 2);
        compare(openSpy.signalArguments[0][0].toString(), "https://eternal-lands.agundur.de/?ref=elklock");
        compare(openSpy.signalArguments[1][0].toString(), "https://eternal-lands.agundur.de/quests.html?ref=elklock");
    }

    function test_timeSource() {
        const component = Qt.createComponent("../package/contents/ui/TimeSourceLink.qml");
        compare(component.status, Component.Ready, component.errorString());
        const timeSource = createTemporaryObject(component, testCase);
        compare(timeSource.text, "Time source: Mercator");
        openSpy.target = timeSource;
        mouseClick(timeSource);
        compare(openSpy.count, 1);
        compare(openSpy.signalArguments[0][0].toString(), "https://mercator.holy-eternalland.de/");
    }

    function test_dailyChoices() {
        const button = findChild(openSpy.target, "dailiesButton");
        const menu = findChild(button, "dailiesMenu");
        const destinations = ["", "haidir.html", "daritha.html", "xaquelina.html"];
        compare(menu.count, destinations.length);
        for (let i = 0; i < destinations.length; ++i) {
            mouseClick(button);
            tryCompare(menu, "opened", true);
            mouseClick(menu.itemAt(i));
            tryCompare(menu, "visible", false);
            compare(openSpy.count, i + 1);
            compare(openSpy.signalArguments[i][0].toString(),
                "https://eternal-lands.agundur.de/dailies/" + destinations[i] + "?ref=elklock");
        }
    }
}
