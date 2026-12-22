import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.sidebarRight.notifications
import Qt5Compat.GraphicalEffects
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

GlassSurface {
    id: root
    radius: Appearance.rounding.normal

    NotificationList {
        anchors.fill: parent
        anchors.margins: 5
    }
}
