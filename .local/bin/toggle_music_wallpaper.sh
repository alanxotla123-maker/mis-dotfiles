#!/usr/bin/env bash
MODE="${1:-toggle}"

qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
var d = desktops();
var mode = '${MODE}';
var next = 'false';

if (mode === 'on' || mode === 'true') {
    next = 'true';
} else if (mode === 'off' || mode === 'false') {
    next = 'false';
} else {
    var anyTrue = false;
    for (var i = 0; i < d.length; i++) {
        d[i].currentConfigGroup = ['Wallpaper', 'com.antigravity.musicwallpaper', 'General'];
        var cur = d[i].readConfig('MusicMode', 'false');
        if (cur === true || cur === 'true' || cur === 1 || cur === '1') {
            anyTrue = true;
            break;
        }
    }
    next = anyTrue ? 'false' : 'true';
}

for (var j = 0; j < d.length; j++) {
    d[j].currentConfigGroup = ['Wallpaper', 'com.antigravity.musicwallpaper', 'General'];
    d[j].writeConfig('MusicMode', next);
}
"
