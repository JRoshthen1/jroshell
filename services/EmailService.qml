pragma Singleton
pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Io
import QtQuick
import "./functions"
Singleton {
    id: root

    // Each entry: emailId, subject, senderName, senderAddr,
    //             date, dateFormatted, hasAttachment, isUnread
    ListModel { id: emailModel }

    readonly property alias emails: emailModel
    readonly property int unreadCount: emailModel.count

    property bool loading: false
    property string error: ""

    readonly property list<string> fetchCommand: [
        "himalaya", "envelope", "list",
        "--folder", "INBOX",
        "-o", "json",
        "not", "flag", "seen"
    ]

    Timer {
        interval: 60000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Process {
        id: fetchProc
        command: root.fetchCommand

        stdout: StdioCollector {
            onStreamFinished: root._handleStdout(this.text)
        }
        stderr: StdioCollector {
            onStreamFinished: root._handleStderr(this.text)
        }
    }

    Process {
        id: previewProc

        stdout: StdioCollector {
            onStreamFinished: root._previewText = this.text
        }
        stderr: StdioCollector {
            onStreamFinished: {
                const err = this.text.trim();
                if (err) root._previewText = "(error fetching preview)\n" + err;
            }
        }
        onRunningChanged: {
            if (!running) root.previewLoading = false;
        }
    }

    // Preview state (owned here, consumed by views)
    property string _previewText: ""
    readonly property alias previewText: root._previewText
    property bool previewLoading: false

    function refresh() {
        if (root.loading) return;
        root.loading = true;
        root.error = "";
        fetchProc.running = false;
        fetchProc.running = true;
    }

    function fetchPreview(id) {
        root.previewLoading = true;
        root._previewText = "";
        previewProc.exec(["himalaya", "message", "read", "-p", String(id)]);
    }

    function clearPreview() {
        root._previewText = "";
        root.previewLoading = false;
    }

    function _handleStdout(text) {
        try {
            if (!text || !text.trim()) {
                root.error = "Empty response from himalaya";
                root.loading = false;
                return;
            }
            const arr = JSON.parse(text);
            if (!Array.isArray(arr)) {
                root.error = "Unexpected JSON format";
                root.loading = false;
                return;
            }
            emailModel.clear();
            for (let i = 0; i < arr.length; i++) {
                const e = arr[i];
                const fromAddr = e.from?.addr ?? "";
                emailModel.append({
                    "emailId":       String(e.id ?? ""),
                    "subject":       e.subject || "(no subject)",
                    "senderName":    e.from?.name || fromAddr || "Unknown",
                    "senderAddr":    fromAddr,
                    "date":          e.date || "",
                    "dateFormatted": DateUtils.niceFormatDate(e.date),
                    "hasAttachment": e.has_attachment ?? false,
                    "isUnread":      true
                });
            }
            root.error = "";
            console.log(`EmailService: loaded ${emailModel.count} unread emails`);
        } catch (err) {
            console.log("Failed to parse email JSON:", err);
            root.error = "Parse error: " + err.message;
        }
        root.loading = false;
    }

    function _handleStderr(text) {
        const t = text?.trim();
        if (t) {
            console.log("himalaya stderr:", t);
            root.error = t;
        }
    }

    Component.onCompleted: root.refresh()
}