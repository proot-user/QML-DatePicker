import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

import "calendar.mjs" as Cal
import "convenience.mjs" as Conv

Rectangle {
    id: root
    property var locale: Qt.locale("en_AU")
    property int firstDayOfWeek: locale.firstDayOfWeek
    property var date: Cal.getCurrentDate()
    property int month: Cal.getCurrentMonth()
    property int year: Cal.getCurrentYear()
    property bool calendarMode: false
    property var todaysDate: Cal.getCurrentDate()

    property var selectionColor: Material.accent
    property var backgroundColor: Material.background
    property var textColor: Material.foreground

    color: "transparent"

    ListModel {
        id: monthModel

        property int offset: -1
        property var monthList: []
        property var lastDay
        property int lastWeekIndex
        property var firstDay
        property int firstWeekIndex

        function initMonths(component)
        {
            let allDays = Cal.getAllDays(root.year, root.month, root.firstDayOfWeek);

            let allWeeks = Cal.toWeeks(allDays);
            for (let i = 0; i < allWeeks.length; ++i) {
                component.append(
                    {
                        "days": { "asList": allWeeks[i] },
                    }
                )
                if (offset != -1) continue;

                for (let j = 0; j < 7; ++j) {
                    if (allWeeks[i][j].month == root.month) {
                        offset = i;
                        break;
                    }
                }
            }
            monthList = allDays.map(day => day.month);
            firstDay = allDays[0];
            lastDay = allDays[allDays.length - 1];
            firstWeekIndex = 0;
            lastWeekIndex = allWeeks.length - 1;
        }

        function insertWeekBefore()
        {
            let newWeek = Cal.getWeekBefore(firstDay);
            lastWeekIndex = Conv.getPrevValue(lastWeekIndex, monthModel.count);
            firstWeekIndex = Conv.getPrevValue(firstWeekIndex, monthModel.count);

            monthModel.get(firstWeekIndex).days = { "asList" : newWeek };
            monthList.splice(0, 0, ...newWeek.map(day => day.month));
            monthList = monthList.slice(0, monthList.length - 7);

            firstDay = newWeek[0];
            lastDay = monthModel.get(lastWeekIndex).days.asList[6];
        }


        function insertWeekAfter()
        {
            firstWeekIndex = Conv.getNextValue(firstWeekIndex, monthModel.count);
            lastWeekIndex = Conv.getNextValue(lastWeekIndex, monthModel.count);
            let newWeek = Cal.getWeekAfter(lastDay);

            monthModel.get(lastWeekIndex).days = { "asList" : newWeek };
            monthList.splice(monthList.length, 0, ...newWeek.map(day => day.month));
            monthList = monthList.slice(7, monthList.length);

            lastDay = newWeek[6];
            firstDay = monthModel.get(firstWeekIndex).days.asList[0];
        }

        Component.onCompleted: {
            initMonths(this)
        }

    }

    Component {
        id: delegateComponent

        Rectangle {
            id: monthRect

            width: root.width
            height: root.height / 6
            color: "transparent"

            property var dataModel: model

            RowLayout { 
                spacing: 0

                Repeater {
                    id: week
                    model: 7

                    Rectangle {
                        property var day: dataModel.days.asList[index]
                        property bool isHovered: false
                        property bool isSelected: root.date.getDate() == day.date && root.date.getMonth() == day.month && root.date.getFullYear() == day.year
                        property bool isTodaysDate: root.todaysDate.getDate() == day.date && root.todaysDate.getMonth() == day.month && root.todaysDate.getFullYear() == day.year

                        function addOpacity(color, opacity)
                        {
                            return Qt.rgba(color.r, color.g, color.b, opacity);
                        }

                        width: root.width / 7
                        height: root.height / 6
                        radius: 3
                        border.color: (root.calendarMode && isSelected) || isHovered ? addOpacity(root.textColor, 0.4) : root.backgroundColor
                        color: root.calendarMode 
                                ? isTodaysDate ? root.selectionColor : isHovered ? addOpacity(root.textColor, 0.4) : root.backgroundColor
                                : isSelected ? root.selectionColor : isHovered ? addOpacity(root.textColor, 0.1) : root.backgroundColor

                        Text {
                            text: day.date
                            color: root.calendarMode
                                   ? isTodaysDate ? root.backgroundColor : isSelected ? root.selectionColor : day.month == root.month ? root.textColor : addOpacity(root.textColor, 0.3)
                                   : isSelected ? root.backgroundColor : day.month == root.month ? root.textColor : addOpacity(root.textColor, 0.3)
                            font.bold: isSelected
                            anchors.centerIn: parent
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            
                            onClicked: {
                                root.date = new Date(day.year, day.month, day.date);
                            }

                            onEntered: {
                                isHovered = true
                            }

                            onExited: {
                                isHovered = false
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: rectView
        anchors.fill: parent
        color: "transparent"

        ColumnLayout {

            RowLayout {

                Text {
                    id: monthYearText
                    text: "  " + root.locale.toString(new Date(root.year, root.month, 1), "MMMM yyyy.")
                    font.pixelSize: 15
                    color: root.textColor
                }

                Label {
                    Layout.fillWidth: true
                }

                Button {
                    id: upBtn
                    text: "▲"
                    bottomPadding: verticalPadding + (down ? 5 : hovered ? 2 : 0)
                    topPadding: verticalPadding - (down ? 5 : hovered ? 2 : 0)
                    rightPadding: 5
                    leftPadding: 0

                    background: Rectangle {
                        opacity: 0
                    }

                    onClicked: {
                        let currentMonth = root.month;
                        while (true) {
                            calendarView.decrementCurrentIndex();
                            let weekNumber = (calendarView.currentIndex + monthModel.offset) % (monthModel.count);
                            for (let day = 0; day < 7; day++) {
                                if (monthModel.get(weekNumber).days.asList[day].date == 1) {
                                    if (currentMonth != root.month) return;
                                }
                            }
                        }
                    }
                }

                Button {
                    text: "▼"
                    topPadding: verticalPadding + (down ? 5 : hovered ? 2 : 0)
                    bottomPadding: verticalPadding - (down ? 5 : hovered ? 2 : 0)
                    rightPadding: 0
                    leftPadding: 5

                    background: Rectangle {
                        opacity: 0
                    }

                    onClicked: {
                        let currentMonth = root.month;
                        while (true) {
                            calendarView.incrementCurrentIndex();
                            let weekNumber = (calendarView.currentIndex + monthModel.offset) % (monthModel.count);
                            for (let day = 0; day < 7; day++) {
                                if (monthModel.get(weekNumber).days.asList[day].date == 1) {
                                    if (currentMonth != root.month) return;
                                }
                            }
                        }
                    }
                }
            }

            DayOfWeekRow {
                locale: root.locale
                Layout.fillWidth: true

                delegate: Text {
                    text: shortName
                    font.pixelSize: 15
                    color: root.textColor
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter

                    required property string shortName
                }
            }

            PathView {
                id: calendarView

                width: root.width
                height: root.height

                snapMode: PathView.SnapOneItem
                preferredHighlightBegin: 0
                preferredHighlightEnd: 0
                highlightRangeMode: PathView.StrictlyEnforceRange
                currentIndex: 0
                clip: true

                model: monthModel
                delegate: delegateComponent

                property int oldIndex: 0

                path: Path {
                    startX: root.width / 2
                    startY: -(root.height / 6) * monthModel.offset + root.height / 12

                    PathLine {
                        relativeX: 0
                        relativeY: (root.height / 6) * calendarView.count
                    }
                }

                onCurrentIndexChanged: {
                    if (Conv.isStepForward(oldIndex, currentIndex, model.count)) {
                        model.insertWeekAfter();
                    }
                    else {
                        model.insertWeekBefore();
                    }
                    oldIndex = currentIndex;

                    let weekNumber = model.offset;
                    let shownDays = Conv.circularSlice(model.monthList, weekNumber * 7, weekNumber * 7 + 42);
                    let newMonth = Cal.prevailingMonth(shownDays);
                    if (root.month != newMonth) {
                        if (root.month == 11 && newMonth == 0) root.year += 1;
                        else if (root.month == 0 && newMonth == 11) root.year -= 1;
                        root.month = newMonth;
                    }
                }

                MouseArea {
                    anchors.fill: parent

                    onWheel: (wheel) => {
                        if (wheel.angleDelta.y < 0) {
                            calendarView.incrementCurrentIndex();
                        }
                        else calendarView.decrementCurrentIndex();
                    }
                }
            }
        }
    }
}