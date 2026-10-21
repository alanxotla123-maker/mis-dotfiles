import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_firstDayOfWeek: firstDayCombo.currentIndex
    property alias cfg_eventLookaheadDays: lookaheadCombo.currentIndex
    property alias cfg_icalUrl: icalUrlField.text
    property alias cfg_icalColor: icalColorField.text
    property alias cfg_icalRefreshMinutes: icalRefreshCombo.currentValue

    // StringList — Plasma config passes this as a JS array.
    property var cfg_enabledCalendarPlugins: []

    function _applyPluginsToCheckboxes() {
        var list = cfg_enabledCalendarPlugins;
        // May arrive as an array or as a comma-joined string depending on KDE version.
        if (typeof list === "string") list = list.split(",").map(function(s) { return s.trim(); });
        pimCheck.checked          = list.indexOf("pimevents") !== -1;
        holidaysCheck.checked     = list.indexOf("holidaysevents") !== -1;
        astronomicalCheck.checked = list.indexOf("astronomicalevents") !== -1;
    }

    function _applyCheckboxesToPlugins() {
        var parts = [];
        if (pimCheck.checked)          parts.push("pimevents");
        if (holidaysCheck.checked)     parts.push("holidaysevents");
        if (astronomicalCheck.checked) parts.push("astronomicalevents");
        cfg_enabledCalendarPlugins = parts;
    }

    // Populate checkboxes once config value is available.
    onCfg_enabledCalendarPluginsChanged: _applyPluginsToCheckboxes()

    ComboBox {
        id: firstDayCombo
        Kirigami.FormData.label: i18n("First day of week:")
        model: [i18n("Sunday"), i18n("Monday")]
    }

    ComboBox {
        id: lookaheadCombo
        Kirigami.FormData.label: i18n("Show events for:")
        model: [i18n("7 days"), i18n("14 days"), i18n("30 days"), i18n("60 days")]
    }

    Item {
        Kirigami.FormData.label: i18n("Calendar sources:")
        implicitHeight: pluginsColumn.implicitHeight
        implicitWidth: pluginsColumn.implicitWidth

        ColumnLayout {
            id: pluginsColumn
            spacing: 4

            CheckBox {
                id: pimCheck
                text: i18n("PIM Events (Akonadi)")
                onCheckedChanged: _applyCheckboxesToPlugins()
            }
            CheckBox {
                id: holidaysCheck
                text: i18n("Holidays")
                onCheckedChanged: _applyCheckboxesToPlugins()
            }
            CheckBox {
                id: astronomicalCheck
                text: i18n("Astronomical Events")
                onCheckedChanged: _applyCheckboxesToPlugins()
            }
        }
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: i18n("Google Calendar / iCal")
    }

    TextField {
        id: icalUrlField
        Kirigami.FormData.label: i18n("Calendar iCal URL:")
        placeholderText: "https://calendar.google.com/calendar/ical/.../basic.ics"
        Layout.fillWidth: true
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Event Pill Color:")
        spacing: 8

        Rectangle {
            width: 24
            height: 24
            radius: 4
            color: icalColorField.text || "#4285F4"
            border.width: 1
            border.color: "#33ffffff"
        }

        TextField {
            id: icalColorField
            placeholderText: "#4285F4"
            implicitWidth: 100
        }
    }

    ComboBox {
        id: icalRefreshCombo
        Kirigami.FormData.label: i18n("Refresh interval:")
        textRole: "text"
        valueRole: "value"
        model: [
            { text: i18n("Every 15 minutes"), value: 15 },
            { text: i18n("Every 30 minutes"), value: 30 },
            { text: i18n("Every 1 hour"), value: 60 },
            { text: i18n("Every 2 hours"), value: 120 }
        ]
        Component.onCompleted: {
            for (var i = 0; i < model.length; i++) {
                if (model[i].value === plasmoid.configuration.icalRefreshMinutes) {
                    currentIndex = i;
                    break;
                }
            }
        }
    }
}
