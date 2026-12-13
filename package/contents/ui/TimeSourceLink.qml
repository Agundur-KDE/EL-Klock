pragma ComponentBehavior: Bound
// SPDX-License-Identifier: GPL-3.0-only
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components 3.0 as PlasmaComponents

PlasmaComponents.ToolButton {
    id: timeSource

    signal openRequested(url destination)

    text: i18n("Time source: Mercator")
    font: Kirigami.Theme.smallFont
    onClicked: timeSource.openRequested("https://mercator.holy-eternalland.de/")
}
