import QtQuick
import QtQuick.Layouts
import qs

// One thing waiting for the user: a permission request, a question, a finished job,
// or a session of another app that is stuck on a prompt.
Rectangle {
    id: root

    property var item          // an entry of Agents.inbox
    property bool open: false

    readonly property var job: item.job
    readonly property var input: item.request ? item.request.input : ({})
    readonly property var questions: item.kind === "ask" ? (input.questions || []) : []
    property var answers: ({})  // question text -> answer, until every question has one
    readonly property var question: questions.find(q => answers[q.question] === undefined) ?? null

    readonly property var look: ({
        perm: { mark: "!", color: Theme.pink },
        ask: { mark: "?", color: Theme.orange },
        done: { mark: "✓", color: Theme.green },
        failed: { mark: "×", color: Theme.hot },
        waiting: { mark: "…", color: Theme.pink }
    })[item.kind]

    signal toggled

    function reply(text) {
        const next = Object.assign({}, answers);
        next[question.question] = text;
        if (Object.keys(next).length >= questions.length)
            job.answer(item.request.id, true, { answers: next });
        else
            answers = next;
    }

    implicitHeight: column.implicitHeight
    radius: 18
    color: Theme.surfaceRaised

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 0

        Item {
            Layout.fillWidth: true
            implicitHeight: 60

            Rectangle {
                id: mark
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                width: 28
                height: 28
                radius: 14
                color: root.look.color

                Text {
                    anchors.centerIn: parent
                    text: root.look.mark
                    font.family: Theme.fontDisplay
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: Theme.onAccent
                }
            }

            Column {
                anchors.left: mark.right
                anchors.leftMargin: 12
                anchors.right: age.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                T {
                    width: parent.width
                    text: root.item.title
                    elide: Text.ElideRight
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                T {
                    text: root.item.name
                    color: Theme.muted
                }
            }

            T {
                id: age
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: Agents.since(root.item.at)
                color: Theme.muted
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.toggled()
            }
        }

        ColumnLayout {
            visible: root.open
            Layout.leftMargin: 16
            Layout.rightMargin: 16
            Layout.bottomMargin: 16
            spacing: 12

            T {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.item.kind === "perm" ? (root.input.description ?? "")
                    : root.item.kind === "ask" ? (root.question?.question ?? "")
                    : root.item.kind === "waiting" ? "Answer it in the app that started this session. The shell can see that it is waiting, but not what it asks."
                    : (root.job?.result ?? "")
                wrapMode: Text.Wrap
                maximumLineCount: 8
                elide: Text.ElideRight
                textFormat: Text.PlainText
                color: Theme.softText
            }

            Mono {
                Layout.fillWidth: true
                visible: root.item.kind === "perm"
                text: root.item.kind !== "perm" ? ""
                    : root.item.request.tool === "Bash" ? (root.input.command ?? "")
                    : JSON.stringify(root.input, null, 2)
            }

            RowLayout {
                visible: root.item.kind === "perm"
                spacing: 8
                uniformCellSizes: true

                Btn {
                    Layout.fillWidth: true
                    text: "Allow once"
                    look: "primary"
                    onClicked: root.job.answer(root.item.request.id, true)
                }

                Btn {
                    Layout.fillWidth: true
                    text: "Deny"
                    onClicked: root.job.answer(root.item.request.id, false)
                }
            }

            RowLayout {
                visible: root.item.kind === "ask"
                spacing: 8

                Repeater {
                    model: root.question?.options ?? []

                    Btn {
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.label
                        onClicked: root.reply(modelData.label)
                    }
                }
            }

            RowLayout {
                visible: root.item.kind === "done" || root.item.kind === "failed"
                spacing: 8
                uniformCellSizes: true

                Btn {
                    Layout.fillWidth: true
                    visible: root.job?.env.kind === "local" && root.job?.sessionId !== ""
                    text: "Open in terminal"
                    look: "primary"
                    onClicked: Agents.openInTerminal(root.job)
                }

                Btn {
                    Layout.fillWidth: true
                    text: "Dismiss"
                    onClicked: Agents.remove(root.job)
                }
            }

            Btn {
                Layout.fillWidth: true
                visible: root.item.kind === "waiting" && Agents.inDesktop(root.item.session)
                text: "Open in Claude"
                look: "primary"
                onClicked: Agents.openInDesktop(root.item.session, "needs-input")
            }

            Field {
                Layout.fillWidth: true
                visible: root.item.kind === "ask" || root.item.kind === "done"
                placeholder: root.item.kind === "ask" ? "Or tell it something else" : "Send a follow-up"
                onSubmitted: text => root.item.kind === "ask" ? root.reply(text) : root.job.send(text)
            }
        }
    }
}
