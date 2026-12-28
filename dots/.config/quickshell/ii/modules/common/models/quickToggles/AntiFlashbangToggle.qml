import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

QuickToggleModel {
    name: MangoAntiFlashbangShader.enabled ? (MangoAntiFlashbangShader.weak ? Translation.tr("Anti-flash: Weak") : Translation.tr("Anti-flash: Strong")) : Translation.tr("Anti-flashbang")
    tooltipText: `${Translation.tr("Anti-flashbang")}: ${MangoAntiFlashbangShader.enabled ? (MangoAntiFlashbangShader.weak ? Translation.tr("Weak") : Translation.tr("Strong")) : Translation.tr("Off")}`
    icon: MangoAntiFlashbangShader.enabled ? (!MangoAntiFlashbangShader.weak ? "flash_off" : "sunny_snowing") : "flash_on"
    toggled: MangoAntiFlashbangShader.enabled

    mainAction: () => {
        MangoAntiFlashbangShader.cycle()
    }
    hasMenu: true
}