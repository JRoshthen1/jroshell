import { Gtk } from "ags/gtk4";
import { createState } from "ags";
import { execAsync } from "ags/process";

type Email = { subject: string; sender: string; date: string };

const [emails, setEmails] = createState<Email[]>([]);
const [loading, setLoading] = createState(true);
let fetched = false;

async function fetchEmails() {
    if (fetched) return;
    fetched = true;
    setLoading(true);
    try {
        const out = await execAsync([ // this doesnt work
            "sh", "-c",
            "echo '' | himalaya envelope list --folder INBOX -o json 'not flag seen'"
        ]);
        const data = JSON.parse(out);
        const parsed: Email[] = data.map((m: any) => ({
            subject: m.subject || "(no subject)",
            sender: m.from?.name || m.from?.address || "Unknown",
            date: m.date ? new Date(m.date).toLocaleString() : "Unknown date",
        }));
        setEmails(parsed);
    } catch (err) {
        console.error("Failed to fetch emails", err);
        setEmails([]);
    } finally {
        setLoading(false);
    }
}

export default function EmailList() {
    fetchEmails();

    return (
        <box orientation={Gtk.Orientation.VERTICAL} vexpand cssClasses={["email-list-container"]}>
            <label label="📬 Recent Emails" cssClasses={["section-title"]} halign={Gtk.Align.START} />
            <scrolledwindow vexpand propagate_natural_height cssClasses={["email-scroll"]}>
                <box orientation={Gtk.Orientation.VERTICAL} spacing={12} cssClasses={["email-list"]}>
                    {loading() ? (
                        <box halign={Gtk.Align.CENTER} cssClasses={["status-box"]}>
                            <label label="⏳" cssClasses={["spinner"]} />
                            <label label="Loading..." cssClasses={["status-text"]} />
                        </box>
                    ) : emails().length === 0 ? (
                        <box halign={Gtk.Align.CENTER} cssClasses={["status-box"]}>
                            <label label="📭" cssClasses={["empty-icon"]} />
                            <label label="No unread emails" cssClasses={["status-text"]} />
                        </box>
                    ) : (
                        emails().map((email, idx) => (
                            <box orientation={Gtk.Orientation.VERTICAL} cssClasses={["email-item"]} key={idx}>
                                <label label={email.subject} cssClasses={["email-subject"]} />
                                <box spacing={8}>
                                    <label label={email.sender} cssClasses={["email-sender"]} />
                                    <label label="•" cssClasses={["email-separator"]} />
                                    <label label={email.date} cssClasses={["email-date"]} />
                                </box>
                            </box>
                        ))
                    )}
                </box>
            </scrolledwindow>
        </box>
    );
}