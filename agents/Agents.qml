pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Hosted jobs, every claude session on this machine (from `claude agents --json`),
// and the processes underneath them.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string claude: home + "/.local/bin/claude"
    readonly property string terminal: "ghostty"

    property bool open: false        // the window
    property string view: "inbox"   // inbox | processes | new
    property double now: Date.now()
    property int nextUid: 1
    property var jobs: []            // Job objects, newest first
    property var sessions: []        // [{ pid, cwd, kind, startedAt, sessionId, name, status }]
    property var procs: ({})         // pid -> { pid, ppid, seconds, rssKb, args, cpu }
    property var children: ({})      // pid -> [proc]
    property var ticks: ({})         // pid -> CPU ticks at the last poll
    property double polledAt: 0
    property var waitingSince: ({})  // sessionId -> when a session of another app was first seen waiting
    property var limits: null        // { five_hour, seven_day: { utilization, resetsAt } }, known once a job has run
    property var projects: []        // folders claude has been used in
    property var sshHosts: []        // [{ name, kind: "ssh", host, dir }] from agents.json

    readonly property var environments: [{ name: "This computer", kind: "local" }].concat(sshHosts)
    readonly property bool busy: jobs.some(j => j.status === "working")

    // What needs the user: pending requests, then finished jobs not yet dismissed.
    readonly property var inbox: buildInbox()

    readonly property var rows: buildRows()

    function start(spec) {
        const job = jobComponent.createObject(root, Object.assign({ uid: nextUid++ }, spec));
        jobs = [job].concat(jobs);
        return job;
    }

    function remove(job) {
        jobs = jobs.filter(j => j !== job);
        job.stop();
        job.destroy();
    }

    // Hands a local job over to a terminal: the hosted process stops and the
    // conversation is resumed there.
    function openInTerminal(job) {
        const cwd = job.cwd, id = job.sessionId;
        remove(job);
        Quickshell.execDetached([terminal, "--working-directory=" + cwd, "-e", claude, "--resume", id]);
    }

    // Claude Desktop runs its sessions with its own bundled copy of the CLI.
    function inDesktop(session) {
        return (procs[session.pid]?.args ?? "").includes("/.config/Claude/claude-code/");
    }

    // Opens a session in Claude Desktop through its claude:// links ("continue" or
    // "needs-input"). The link wants the app's own id for the chat, which is the name of
    // the app's session file that records this CLI session id; without a match the app
    // is just brought forward.
    function openInDesktop(session, verb) {
        Quickshell.execDetached(["sh", "-c", `
            f=$(grep -l -E "\"cliSessionId\": *\"$1\"" "$HOME"/.config/Claude/claude-code-sessions/*/*/local_*.json 2>/dev/null | head -n 1)
            [ -n "$f" ] && exec claude-desktop "claude://code/$2?session=$(basename "$f" .json)"
            exec claude-desktop
        `, "sh", session.sessionId, verb]);
    }

    // Tab and Shift+Tab step through the views.
    function cycleView(step) {
        const views = ["inbox", "processes", "new"];
        view = views[(views.indexOf(view) + step + views.length) % views.length];
    }

    function duration(seconds) {
        return seconds < 60 ? Math.max(0, Math.round(seconds)) + " s"
            : seconds < 3600 ? Math.round(seconds / 60) + " min"
            : Math.round(seconds / 3600) + " h";
    }

    function since(time) {
        return duration((now - time) / 1000);
    }

    function memory(kb) {
        return kb < 1000000 ? Math.round(kb / 1024) + " MB" : (kb / 1048576).toFixed(1) + " GB";
    }

    function tilde(path) {
        return path.startsWith(home) ? "~" + path.slice(home.length) : path;
    }

    function buildInbox() {
        const out = [];
        for (const job of jobs) {
            for (const p of job.pending) {
                const ask = p.tool === "AskUserQuestion";
                out.push({
                    key: p.id, job: job, name: job.name, request: p, kind: ask ? "ask" : "perm", at: p.at,
                    title: ask ? (p.input.questions?.[0]?.question ?? "A question")
                        : p.tool === "Bash" ? "Run a command?" : `Use ${p.tool}?`
                });
            }
            if (job.status === "done" || job.status === "failed")
                out.push({
                    key: "done" + job.uid, job: job, name: job.name, kind: job.status, at: job.changedAt,
                    title: job.status === "done" ? "Finished" : "Stopped with an error"
                });
        }
        // Sessions of other apps (Claude Desktop, a terminal) stuck on a prompt. The CLI only
        // says that they wait, not for what, so these cannot be answered from here.
        for (const session of sessions) {
            if (session.status === "waiting" && !jobs.some(j => j.sessionId === session.sessionId))
                out.push({
                    key: "w" + session.sessionId, job: null, session: session, name: session.name || tilde(session.cwd), kind: "waiting",
                    at: waitingSince[session.sessionId] ?? now, title: "Waiting: " + (session.waitingFor || "needs you")
                });
        }
        return out;
    }

    function buildRows() {
        const out = [];
        const descend = (pid, depth) => {
            for (const p of children[pid] || []) {
                out.push({ key: "p" + p.pid, depth: depth, proc: p });
                if (depth < 3)
                    descend(p.pid, depth + 1);
            }
        };
        const mine = new Set();
        for (const job of jobs) {
            mine.add(job.sessionId);
            out.push({ key: "j" + job.uid, depth: 0, job: job, proc: procs[job.pid] });
            for (const sub of job.subs)
                out.push({ key: "t" + sub.id, depth: 1, sub: sub });
            descend(job.pid, 1);
        }
        for (const session of sessions) {
            if (mine.has(session.sessionId))
                continue;
            out.push({ key: "s" + session.sessionId, depth: 0, session: session, proc: procs[session.pid] });
            descend(session.pid, 1);
        }
        return out;
    }

    function readPoll(text) {
        const [list, ps, stat] = text.split("\n@@\n");
        try {
            sessions = JSON.parse(list);
        } catch (e) {
            sessions = [];
        }
        const since = {};
        for (const s of sessions) {
            if (s.status === "waiting")
                since[s.sessionId] = waitingSince[s.sessionId] ?? Date.now();
        }
        waitingSince = since;

        const seconds = (Date.now() - polledAt) / 1000, newTicks = {};
        for (const line of (stat || "").split("\n")) {
            // "pid (comm) state ppid ... utime stime": the name may contain spaces, so split after it.
            const rest = line.slice(line.lastIndexOf(")") + 2).split(" ");
            newTicks[parseInt(line)] = Number(rest[11]) + Number(rest[12]);
        }

        const all = {}, byParent = {};
        for (const line of (ps || "").split("\n")) {
            const m = line.match(/^\s*(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(.*)$/);
            if (!m)
                continue;
            const pid = Number(m[1]);
            const p = {
                pid: pid, ppid: Number(m[2]), seconds: Number(m[3]), rssKb: Number(m[4]), args: m[5],
                // Ticks are 1/100 s, so ticks per second is already a percentage of one core.
                cpu: ticks[pid] !== undefined && polledAt ? Math.round((newTicks[pid] - ticks[pid]) / seconds) : 0
            };
            all[pid] = p;
            (byParent[p.ppid] = byParent[p.ppid] || []).push(p);
        }
        ticks = newTicks;
        polledAt = Date.now();
        procs = all;
        children = byParent;
        now = Date.now();
    }

    // qs -c myshell ipc call agents toggle
    IpcHandler {
        target: "agents"

        function toggle(): void { root.open = !root.open; }
        function view(name: string): void {
            root.view = name;
            root.open = true;
        }
    }

    Component {
        id: jobComponent
        Job {}
    }

    Timer {
        // Slower while the window is closed: then only the bar's count depends on it.
        interval: root.open ? 3000 : 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }

    Process {
        id: poll
        command: ["sh", "-c", `"$0" agents --json; printf '\\n@@\\n'; ps -eo pid=,ppid=,etimes=,rss=,args=; printf '\\n@@\\n'; cat /proc/[0-9]*/stat 2>/dev/null`, root.claude]
        stdout: StdioCollector {
            onStreamFinished: root.readPoll(text)
        }
    }

    // Folders claude already knows, minus its own worktrees.
    FileView {
        path: root.home + "/.claude.json"
        onLoaded: {
            try {
                root.projects = Object.keys(JSON.parse(text()).projects || {}).filter(p => !p.includes("/.claude/worktrees/")).reverse();
            } catch (e) {
                root.projects = [];
            }
        }
    }

    // Optional: { "ssh": [{ "name": "homelab", "host": "homelab", "dir": "~/src/project" }] }
    FileView {
        path: root.home + "/.config/quickshell/agents.json"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.sshHosts = (JSON.parse(text()).ssh || []).map(h => ({ name: h.name || h.host, kind: "ssh", host: h.host, dir: h.dir || "~" }));
            } catch (e) {
                root.sshHosts = [];
            }
        }
    }
}
