pragma Singleton

import QtQuick

QtObject {
    property bool glassEnabled: true

    function toggleGlass() {
        glassEnabled = !glassEnabled;
        return glassEnabled;
    }

    function surface(base, accent) {
        if (!glassEnabled)
            return base;

        const tint = 0.14;
        return Qt.rgba(
            base.r * (1 - tint) + accent.r * tint,
            base.g * (1 - tint) + accent.g * tint,
            base.b * (1 - tint) + accent.b * tint,
            0.76
        );
    }

    function outline(base, accent) {
        if (!glassEnabled)
            return base;

        return Qt.rgba(accent.r, accent.g, accent.b, 0.65);
    }
}
