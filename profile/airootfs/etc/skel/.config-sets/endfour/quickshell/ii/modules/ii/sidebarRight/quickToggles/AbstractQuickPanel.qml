import QtQuick
import qs.modules.common
import qs.modules.common.widgets

GlassSurface {
    id: root

    radius: Appearance.rounding.normal

    signal openAudioOutputDialog()
    signal openAudioInputDialog()
    signal openBluetoothDialog()
    signal openNightLightDialog()
    signal openWifiDialog()
}
