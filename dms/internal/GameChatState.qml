pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    property Item supervisor: null
    readonly property var settings: supervisor?.pluginData ?? ({})
    readonly property bool manageDaemon: settings.manageDaemon ?? true
    readonly property string managedGameName: Quickshell.env("CATCHALL_SINK") || "catchall_sink"
    readonly property string managedChatName: Quickshell.env("DISCORD_SINK") || "discord_sink"
    readonly property string gameName: settings.gameSink || (manageDaemon ? managedGameName : "catchall_sink")
    readonly property string chatName: settings.chatSink || (manageDaemon ? managedChatName : "discord_sink")
    readonly property string nameError: {
        const valid = /^[A-Za-z0-9_.-]+$/;
        if (!valid.test(gameName) || !valid.test(chatName))
            return "Sink names can only use letters, digits, dots, underscores and hyphens.";
        if (gameName === chatName)
            return "Game and Chat must use different sink names.";
        if (manageDaemon && (gameName !== managedGameName || chatName !== managedChatName))
            return `The shell daemon uses Game “${managedGameName}” and Chat “${managedChatName}”. Match those names or leave both fields blank.`;
        return "";
    }

    readonly property var gameNode: findSink(gameName)
    readonly property var chatNode: findSink(chatName)
    readonly property var trackedNodes: [gameNode, chatNode].filter((node, index, nodes) => node && nodes.indexOf(node) === index)
    readonly property int gamePercent: percentOf(gameNode)
    readonly property int chatPercent: percentOf(chatNode)
    readonly property string gameText: volumeText(gameNode, gamePercent)
    readonly property string chatText: volumeText(chatNode, chatPercent)
    readonly property bool ready: !nameError && gamePercent >= 0 && chatPercent >= 0
    readonly property bool loading: !ready && !nameError && !graceElapsed
    property bool graceElapsed: false
    readonly property var evenVolumes: ({ game: 50, chat: 50 })
    property var volumesBeforeSilence: evenVolumes

    readonly property var issue: {
        if (nameError)
            return { title: nameError, detail: "" };
        const launchIssue = manageDaemon && supervisor ? supervisor.commandError || supervisor.failure : "";
        const diagnostic = manageDaemon ? supervisor?.lastDiagnostic ?? "" : "Check your routing service.";
        if (launchIssue)
            return { title: supervisor.phase === "retry" ? `${launchIssue} Retrying in 5 s.` : launchIssue, detail: diagnostic };
        if (ready || loading)
            return null;
        const sides = [
            { label: "Game", name: gameName, node: gameNode, percent: gamePercent },
            { label: "Chat", name: chatName, node: chatNode, percent: chatPercent }
        ].filter(side => side.percent < 0);
        const absent = sides.filter(side => !side.node);
        const affected = absent.length ? absent : sides;
        const labels = affected.map(side => side.label).join(" and ");
        const names = affected.map(side => `“${side.name}”`).join(" and ");
        return {
            title: absent.length ? `${labels} output not found` : `${labels} volume not available`,
            detail: [`Looked for ${names}`, diagnostic].filter(line => line).join("\n")
        };
    }

    function findSink(name) {
        return Pipewire.nodes.values.find(node => node.name === name && node.isSink && !node.isStream) ?? null;
    }

    function percentOf(node) {
        if (!node?.ready || !node.audio?.volumes.length || !Number.isFinite(node.audio.volume))
            return -1;
        return Math.round(node.audio.volume * 100);
    }

    function volumeText(node, percent) {
        if (percent >= 0)
            return `${percent}%`;
        if (loading)
            return "Waiting…";
        return node ? "Not available" : "Not found";
    }

    function clampPercent(value) {
        return Math.max(0, Math.min(100, Math.round(value)));
    }

    function setMix(chatTarget) {
        if (!ready)
            return;
        const target = clampPercent(chatTarget);
        volumesBeforeSilence = evenVolumes;
        setVolumes(100 - target, target);
    }

    function setVolumes(game, chat) {
        if (nameError)
            return;
        if (gamePercent >= 0 && game >= 0)
            gameNode.audio.volume = game / 100;
        if (chatPercent >= 0 && chat >= 0)
            chatNode.audio.volume = chat / 100;
    }

    function toggleGame() {
        if (gamePercent > 0)
            silence(0, 100);
        else
            restoreVolumes();
    }

    function toggleChat() {
        if (chatPercent > 0)
            silence(100, 0);
        else
            restoreVolumes();
    }

    function silence(game, chat) {
        if (gamePercent !== 0 && chatPercent !== 0)
            volumesBeforeSilence = { game: gamePercent, chat: chatPercent };
        setVolumes(game, chat);
    }

    function restoreVolumes() {
        const { game, chat } = volumesBeforeSilence;
        volumesBeforeSilence = evenVolumes;
        setVolumes(game, chat);
    }

    function restartGrace() {
        graceElapsed = false;
        if (!ready)
            graceTimer.restart();
    }

    onGameNameChanged: restartGrace()
    onChatNameChanged: restartGrace()
    onReadyChanged: restartGrace()

    Timer {
        id: graceTimer
        interval: 1500
        running: !root.ready && !root.graceElapsed
        onTriggered: root.graceElapsed = true
    }

    PwObjectTracker {
        objects: root.trackedNodes
    }
}
