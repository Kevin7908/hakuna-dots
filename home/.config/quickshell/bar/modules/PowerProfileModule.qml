// Power profile. Click cycles power saver → balanced → performance.
import QtQuick

import qs.services
import qs.theme

BarModule {
    // Speedometer, leaf, scale.
    icon: String.fromCodePoint(PowerMode.performance ? 0xF04C5 : PowerMode.saver ? 0xF032A : 0xF05D1)
    iconColor: PowerMode.performance ? Theme.critical : PowerMode.saver ? Theme.green : Theme.text

    onClicked: PowerMode.cycle()
}
