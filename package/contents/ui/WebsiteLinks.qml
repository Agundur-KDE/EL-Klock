pragma ComponentBehavior: Bound
// SPDX-License-Identifier: GPL-3.0-only
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components 3.0 as PlasmaComponents

RowLayout {
    id: links

    signal openRequested(url destination)

    function openWebsite(path) {
        links.openRequested("https://eternal-lands.agundur.de/" + path + "?ref=elklock");
    }

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Button {
        objectName: "websiteButton"
        text: i18n("Website")
        icon.name: "internet-services"
        onClicked: links.openWebsite("")
    }

    PlasmaComponents.Button {
        objectName: "dailiesButton"
        text: i18n("Dailies")
        icon.name: "go-down"
        onClicked: dailiesMenu.open()

        PlasmaComponents.Menu {
            id: dailiesMenu
            objectName: "dailiesMenu"
            y: -height

            PlasmaComponents.MenuItem {
                text: i18n("All dailies")
                onTriggered: links.openWebsite("dailies/")
            }
            PlasmaComponents.MenuItem {
                text: "Haidir"
                onTriggered: links.openWebsite("dailies/haidir.html")
            }
            PlasmaComponents.MenuItem {
                text: "Daritha"
                onTriggered: links.openWebsite("dailies/daritha.html")
            }
            PlasmaComponents.MenuItem {
                text: "Xaquelina"
                onTriggered: links.openWebsite("dailies/xaquelina.html")
            }
        }
    }

    PlasmaComponents.Button {
        objectName: "questsButton"
        text: i18n("Quests")
        onClicked: links.openWebsite("quests.html")
    }
}
