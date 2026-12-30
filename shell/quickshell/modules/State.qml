pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Feather state: ~/.local/share/feather/state.json, written by the parent
// agent (points, quests, subjects, unlocks...). The shell only reads it.
// If the file is missing/unparseable the sample below is shown and
// `source` says "sample" so nobody mistakes demo numbers for real ones.
Item {
    id: state
    visible: false

    property string source: "sample"          // sample | file
    property string currentWorkspace: "dashboard"
    property bool surfaceVisible: true        // Dashboard/Ilm/Build/Misc card
    property var data: sampleData()

    readonly property string statePath:
        Quickshell.env("HOME") + "/.local/share/feather/state.json"

    function sampleData() {
        return {
            childName: "Explorer",
            points: 340, streakDays: 5, level: 4, xp: 620, xpNext: 1000,
            screenTime: { usedMin: 74, limitMin: 180,
                apps: [ { name: "Learn", min: 38 }, { name: "Code", min: 24 },
                        { name: "Browser", min: 12 } ] },
            quests: [
                { title: "Finish Fractions ch. 3", points: 40, done: false },
                { title: "Code for 20 minutes", points: 30, done: true },
                { title: "Read 10 pages", points: 20, done: false }
            ],
            upNext: [
                { title: "Maths — Fractions", detail: "Chapter 3 · 15 min", workspace: "ilm" },
                { title: "Python — Turtle drawing", detail: "Mission 4", workspace: "build" }
            ],
            subjects: [
                { name: "Maths", chapters: [
                    { title: "Numbers", done: true, current: false },
                    { title: "Addition & subtraction", done: true, current: false },
                    { title: "Fractions", done: false, current: true },
                    { title: "Shapes", done: false, current: false } ] },
                { name: "Science", chapters: [
                    { title: "Plants", done: true, current: false },
                    { title: "Water cycle", done: false, current: true },
                    { title: "Simple machines", done: false, current: false } ] },
                { name: "Reading", chapters: [
                    { title: "Short stories", done: false, current: true },
                    { title: "Poems", done: false, current: false } ] }
            ],
            buildStages: [
                { name: "Python", status: "current", progress: 0.55,
                  missions: ["Hello, turtle", "Guess the number", "File organizer"] },
                { name: "Linux", status: "locked", progress: 0.0,
                  missions: ["Terminal basics", "Files & folders"] },
                { name: "Arduino", status: "locked", progress: 0.0,
                  missions: ["Blink an LED", "Read a sensor"] }
            ],
            unlocks: [
                { title: "Parent-picked video (20 min)", kind: "video", cost: 120, unlocked: false },
                { title: "Drawing game session", kind: "game", cost: 200, unlocked: false },
                { title: "Extra Code time +30 min", kind: "time", cost: 80, unlocked: true }
            ]
        };
    }

    function applyJson(text) {
        try {
            var parsed = JSON.parse(text);
            var merged = sampleData();
            for (var key in parsed) merged[key] = parsed[key];
            data = merged;
            source = "file";
        } catch (e) {
            source = "sample";   // keep last good/sample data, never blank
        }
    }

    function reload() {
        if (!reader.running) reader.running = true;
    }

    // Run one allow-listed command from QML (swaymsg/wpctl/...). Arguments
    // are an array, never a shell string built from state.json content.
    function run(argv) {
        if (runner.running) return;
        runner.command = argv;
        runner.running = true;
    }

    function goWorkspace(name) {
        currentWorkspace = name;
        surfaceVisible = true;
        run(["swaymsg", "workspace", name]);
    }

    function launch(appId, workspace, argv) {
        if (workspace) {
            currentWorkspace = workspace;
            run(["swaymsg", "workspace", workspace]);
        }
        surfaceVisible = false;   // the app owns the workspace now
        run(argv);
    }

    Process {
        id: reader
        command: ["cat", state.statePath]
        stdout: StdioCollector {
            onStreamFinished: state.applyJson(this.text)
        }
        onExited: function(exitCode) {
            if (exitCode !== 0) state.source = "sample";
        }
    }

    Process { id: runner }

    Timer {
        interval: 15000
        running: true
        repeat: true
        onTriggered: state.reload()
    }

    Component.onCompleted: reload()
}
