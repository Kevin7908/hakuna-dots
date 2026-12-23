// Battery level and charging state. Hidden on machines without a battery.
import QtQuick

import qs.services
import qs.theme

BarModule {
    visible: Battery.available
    icon: {
        if (Battery.charging)
            return String.fromCodePoint(0xF0084)
        if (Battery.percent >= 95)
            return String.fromCodePoint(0xF0079)
        // battery_10 … battery_90 are consecutive code points.
        const step = Math.max(0, Math.min(8, Math.floor(Battery.percent / 10) - 1))
        return String.fromCodePoint(0xF007A + step)
    }
    iconColor: {
        if (Battery.charging)
            return Theme.green
        if (Battery.percent <= 15)
            return Theme.critical
        return Battery.percent <= 30 ? Theme.warning : Theme.text
    }
    label: `${Battery.percent}%`
}
