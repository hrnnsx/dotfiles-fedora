pragma Singleton

import Quickshell
import QtQuick

Singleton {
    signal startMenuRequested(string screenName)
    signal connectivityRequested(string screenName)
}
