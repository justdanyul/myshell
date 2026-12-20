import Quickshell
import Quickshell.Io
import QtQuick

// One claude session hosted by the shell. It speaks the CLI's stream-json protocol:
// messages arrive as JSON lines on stdout, and permission requests are answered on stdin.
// The session ends when the shell does.
Scope {
    id: job

    required property int uid
    required property string prompt
    required property string cwd
    required property string mode    // plan | manual | auto
    required property var env        // { name, kind: "local" | "ssh", host }
    property bool worktree: false

    readonly property string name: cwd.replace(/\/+$/, "").split("/").pop()
    readonly property var pid: proc.processId
    property string sessionId
    property string status: "working"   // working | waiting | done | failed
    property string activity: prompt
    property string result
    property double startedAt: Date.now()
    property double changedAt: Date.now()
    property var log: ["You: " + prompt, ""]
    property var pending: []            // [{ id, tool, input, at }] permission requests and questions
    property var subs: []               // [{ id, kind, what, at }] tool calls in flight

    function describe(tool, input) {
        if (tool === "Agent" || tool === "Task")
            return { kind: "Subagent", what: input.description || input.subagent_type || "" };
        if (tool === "Bash")
            return { kind: "Shell", what: input.command || "" };
        return { kind: tool, what: input.file_path || input.pattern || input.url || input.query || "" };
    }

    function note(line) {
        log = log.concat(line.split("\n")).slice(-40);
    }

    function write(message) {
        proc.write(JSON.stringify(message) + "\n");
    }

    function send(text) {
        write({ type: "user", message: { role: "user", content: text } });
        note("\nYou: " + text);
        activity = text;
        status = "working";
    }

    // Answers a pending request. `extra` is merged into the tool input when allowing
    // (question answers go there) and is the reason when denying.
    function answer(id, allow, extra) {
        const request = pending.find(p => p.id === id);
        if (!request)
            return;
        write({
            type: "control_response",
            response: {
                subtype: "success",
                request_id: id,
                response: allow
                    ? { behavior: "allow", updatedInput: Object.assign({}, request.input, extra || {}) }
                    : { behavior: "deny", message: extra || "The user denied this." }
            }
        });
        pending = pending.filter(p => p.id !== id);
        if (pending.length === 0)
            status = "working";
    }

    function stop() {
        proc.running = false;
    }

    function handle(m) {
        changedAt = Date.now();
        if (m.type === "system" && m.subtype === "init") {
            sessionId = m.session_id;
        } else if (m.type === "control_request" && m.request.subtype === "can_use_tool") {
            pending = pending.concat({ id: m.request_id, tool: m.request.tool_name, input: m.request.input || {}, at: Date.now() });
            status = "waiting";
        } else if (m.type === "assistant" && !m.parent_tool_use_id) {
            for (const block of m.message.content) {
                if (block.type === "text" && block.text.trim()) {
                    activity = block.text.trim().split("\n")[0];
                    note(block.text.trim());
                } else if (block.type === "tool_use") {
                    const d = describe(block.name, block.input || {});
                    subs = subs.concat({ id: block.id, kind: d.kind, what: d.what, at: Date.now() });
                    note(`${d.kind}  ${d.what}`);
                }
            }
        } else if (m.type === "user" && Array.isArray(m.message.content)) {
            const finished = m.message.content.filter(b => b.type === "tool_result").map(b => b.tool_use_id);
            subs = subs.filter(s => !finished.includes(s.id));
        } else if (m.type === "rate_limit_event") {
            Agents.limits = m.rate_limit_info.unifiedWindows ?? Agents.limits;
        } else if (m.type === "result") {
            result = m.result || "";
            status = m.is_error ? "failed" : "done";
            subs = [];
            pending = [];
        }
    }

    Process {
        id: proc

        readonly property var args: ["-p", "--output-format", "stream-json", "--input-format", "stream-json", "--verbose",
            "--permission-prompt-tool", "stdio", "--permission-mode", job.mode].concat(job.worktree ? ["--worktree"] : [])

        running: true
        stdinEnabled: true
        workingDirectory: job.env.kind === "ssh" ? Agents.home : job.cwd
        // Over SSH the folder comes from the user's own agents.json, so it is passed as written.
        command: job.env.kind === "ssh"
            ? ["ssh", job.env.host, `cd ${job.cwd} && claude ${args.join(" ")}`]
            : [Agents.claude].concat(args)

        onStarted: job.write({ type: "user", message: { role: "user", content: job.prompt } })
        onExited: {
            if (job.status === "working" || job.status === "waiting") {
                job.status = "failed";
                job.result = job.result || "The session stopped.";
                job.subs = [];
                job.pending = [];
            }
        }

        stdout: SplitParser {
            onRead: line => {
                let message;
                try {
                    message = JSON.parse(line);
                } catch (e) {
                    return;
                }
                job.handle(message);
            }
        }
        stderr: SplitParser {
            onRead: line => job.note(line)
        }
    }
}
