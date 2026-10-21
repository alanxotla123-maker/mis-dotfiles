// IcsParser.js — RFC 5545 iCalendar Parser for Plasma Calendar Widget
.pragma library

function unfold(raw) {
    if (!raw) return "";
    return raw.replace(/\r\n[ \t]/g, "").replace(/\n[ \t]/g, "");
}

function unescapeText(str) {
    if (!str) return "";
    return str.replace(/\\([,;nN\\])/g, function(match, c) {
        if (c === "n" || c === "N") return "\n";
        return c;
    });
}

function parseIcsDate(val, paramStr) {
    if (!val) return null;
    val = val.trim();
    var isDateOnly = (paramStr && paramStr.indexOf("VALUE=DATE") !== -1) || /^\d{8}$/.test(val);
    if (isDateOnly) {
        var y = parseInt(val.substring(0, 4), 10);
        var m = parseInt(val.substring(4, 6), 10) - 1;
        var d = parseInt(val.substring(6, 8), 10);
        return { date: new Date(y, m, d, 0, 0, 0), isAllDay: true };
    }
    var match = val.match(/^(\d{4})(\d{2})(\d{2})T(\d{2})(\d{2})(\d{2})(Z)?/);
    if (match) {
        var y = parseInt(match[1], 10);
        var mo = parseInt(match[2], 10) - 1;
        var d = parseInt(match[3], 10);
        var h = parseInt(match[4], 10);
        var mi = parseInt(match[5], 10);
        var s = parseInt(match[6], 10);
        var isUtc = (match[7] === "Z");
        var dt = isUtc ? new Date(Date.UTC(y, mo, d, h, mi, s)) : new Date(y, mo, d, h, mi, s);
        return { date: dt, isAllDay: false };
    }
    return null;
}

function parseIcsEvents(icsText, rangeStart, rangeEnd, defaultColor) {
    if (!icsText) return [];
    var text = unfold(icsText);
    var lines = text.split(/\r?\n/);

    var rawEvents = [];
    var inEvent = false;
    var cur = null;
    var color = defaultColor && defaultColor.length > 0 ? defaultColor : "#4285F4";

    for (var i = 0; i < lines.length; i++) {
        var line = lines[i].trim();
        if (!line) continue;
        if (line === "BEGIN:VEVENT") {
            inEvent = true;
            cur = { color: color, eventType: "Event" };
            continue;
        }
        if (line === "END:VEVENT") {
            if (inEvent && cur && cur.start) {
                rawEvents.push(cur);
            }
            inEvent = false;
            cur = null;
            continue;
        }
        if (!inEvent || !cur) continue;

        var colonIdx = line.indexOf(":");
        if (colonIdx === -1) continue;
        var fullProp = line.substring(0, colonIdx);
        var propVal = line.substring(colonIdx + 1);

        var propName = fullProp;
        var propParams = "";
        var semiIdx = fullProp.indexOf(";");
        if (semiIdx !== -1) {
            propName = fullProp.substring(0, semiIdx);
            propParams = fullProp.substring(semiIdx + 1);
        }
        propName = propName.toUpperCase();

        if (propName === "SUMMARY") {
            cur.title = unescapeText(propVal);
        } else if (propName === "DESCRIPTION") {
            cur.description = unescapeText(propVal);
        } else if (propName === "LOCATION") {
            cur.location = unescapeText(propVal);
        } else if (propName === "DTSTART") {
            var pStart = parseIcsDate(propVal, propParams);
            if (pStart) {
                cur.start = pStart.date;
                cur.isAllDay = pStart.isAllDay;
            }
        } else if (propName === "DTEND") {
            var pEnd = parseIcsDate(propVal, propParams);
            if (pEnd) cur.end = pEnd.date;
        } else if (propName === "RRULE") {
            cur.rrule = propVal;
        } else if (propName === "STATUS") {
            cur.status = propVal.toUpperCase();
        }
    }

    var DAY_MAP = { "SU": 0, "MO": 1, "TU": 2, "WE": 3, "TH": 4, "FR": 5, "SA": 6 };
    var instances = [];
    var startTime = rangeStart.getTime();
    var endTime = rangeEnd.getTime();

    for (var k = 0; k < rawEvents.length; k++) {
        var ev = rawEvents[k];
        if (!ev.start || ev.status === "CANCELLED") continue;

        var duration = 3600000;
        if (ev.end) {
            duration = Math.max(0, ev.end.getTime() - ev.start.getTime());
        } else if (ev.isAllDay) {
            duration = 86400000;
        }

        if (!ev.rrule) {
            var evEnd = new Date(ev.start.getTime() + duration);
            if (ev.start.getTime() <= endTime && evEnd.getTime() >= startTime) {
                instances.push({
                    title: ev.title || "Untitled",
                    startDateTime: ev.start,
                    endDateTime: evEnd,
                    isAllDay: !!ev.isAllDay,
                    eventColor: ev.color,
                    eventType: ev.eventType,
                    description: ev.description || "",
                    location: ev.location || ""
                });
            }
            continue;
        }

        // Parse RRULE
        var parts = ev.rrule.split(";");
        var rule = {};
        for (var pi = 0; pi < parts.length; pi++) {
            var eq = parts[pi].indexOf("=");
            if (eq !== -1) {
                rule[parts[pi].substring(0, eq).toUpperCase()] = parts[pi].substring(eq + 1);
            }
        }

        var freq = rule.FREQ ? rule.FREQ.toUpperCase() : "";
        var interval = rule.INTERVAL ? parseInt(rule.INTERVAL, 10) : 1;
        if (interval < 1) interval = 1;

        var until = null;
        if (rule.UNTIL) {
            var pu = parseIcsDate(rule.UNTIL, "");
            if (pu) until = pu.date;
        }
        var count = rule.COUNT ? parseInt(rule.COUNT, 10) : 9999;
        var byDay = null;
        if (rule.BYDAY) {
            byDay = rule.BYDAY.split(",").map(function(s) {
                s = s.trim().toUpperCase();
                return s.length >= 2 ? s.slice(-2) : s;
            });
        }

        var generated = 0;

        if (freq === "DAILY") {
            var curDate = new Date(ev.start.getTime());
            while (curDate.getTime() <= endTime && (!until || curDate.getTime() <= until.getTime()) && generated < count) {
                if (curDate.getTime() + duration >= startTime) {
                    instances.push({
                        title: ev.title || "Untitled",
                        startDateTime: new Date(curDate.getTime()),
                        endDateTime: new Date(curDate.getTime() + duration),
                        isAllDay: !!ev.isAllDay,
                        eventColor: ev.color,
                        eventType: ev.eventType,
                        description: ev.description || "",
                        location: ev.location || ""
                    });
                }
                generated++;
                curDate.setDate(curDate.getDate() + interval);
            }
        } else if (freq === "WEEKLY") {
            var targetDays = byDay ? byDay.map(function(d) { return DAY_MAP[d]; }).filter(function(n) { return n !== undefined; }) : [ev.start.getDay()];
            var weekStart = new Date(ev.start.getTime());
            weekStart.setDate(weekStart.getDate() - weekStart.getDay()); // Sunday of start week

            while (weekStart.getTime() <= endTime && (!until || weekStart.getTime() <= until.getTime()) && generated < count) {
                for (var ti = 0; ti < targetDays.length; ti++) {
                    var dayNum = targetDays[ti];
                    var instDate = new Date(weekStart.getFullYear(), weekStart.getMonth(), weekStart.getDate() + dayNum, ev.start.getHours(), ev.start.getMinutes(), ev.start.getSeconds());
                    if (instDate.getTime() < ev.start.getTime()) continue;
                    if (until && instDate.getTime() > until.getTime()) continue;
                    if (instDate.getTime() + duration >= startTime && instDate.getTime() <= endTime) {
                        instances.push({
                            title: ev.title || "Untitled",
                            startDateTime: instDate,
                            endDateTime: new Date(instDate.getTime() + duration),
                            isAllDay: !!ev.isAllDay,
                            eventColor: ev.color,
                            eventType: ev.eventType,
                            description: ev.description || "",
                            location: ev.location || ""
                        });
                    }
                    generated++;
                    if (generated >= count) break;
                }
                weekStart.setDate(weekStart.getDate() + (7 * interval));
            }
        } else if (freq === "MONTHLY") {
            var mDate = new Date(ev.start.getTime());
            while (mDate.getTime() <= endTime && (!until || mDate.getTime() <= until.getTime()) && generated < count) {
                if (mDate.getTime() + duration >= startTime) {
                    instances.push({
                        title: ev.title || "Untitled",
                        startDateTime: new Date(mDate.getTime()),
                        endDateTime: new Date(mDate.getTime() + duration),
                        isAllDay: !!ev.isAllDay,
                        eventColor: ev.color,
                        eventType: ev.eventType,
                        description: ev.description || "",
                        location: ev.location || ""
                    });
                }
                generated++;
                mDate.setMonth(mDate.getMonth() + interval);
            }
        }
    }

    instances.sort(function(a, b) {
        if (a.isAllDay && !b.isAllDay) return -1;
        if (!a.isAllDay && b.isAllDay) return 1;
        return a.startDateTime.getTime() - b.startDateTime.getTime();
    });

    return instances;
}
