import { Gtk } from "ags/gtk4";
import { createState } from "ags";
import { execAsync } from "ags/process";

type Email = { subject: string; sender: string; date: string };

const [emails, setEmails] = createState<Email[]>([]);
let fetched = false;

async function fetchEmails() {
    if (fetched) return;
    fetched = true;
    try {
        // Fix: use correct himalaya command
        const out = await execAsync('himalaya envelope list --folder INBOX -o json "not flag seen"');
        const data = JSON.parse(out);
        const parsed: Email[] = data.map((m: any) => ({
            subject: m.subject,
            sender: m.from.name || m.from.address,
            date: new Date(m.date).toLocaleString(),
        }));
        setEmails(parsed);
    } catch (err) {
        console.error("Failed to fetch emails", err);
    }
}

export default function EmailList() {
    fetchEmails();

    return (
        <scrolledwindow vexpand>
            <box orientation={Gtk.Orientation.VERTICAL} spacing={5}>
                {emails().map(email => (
                    <box orientation={Gtk.Orientation.VERTICAL} css="border-bottom: 1px solid gray; padding: 5px;">
                        <label label={email.subject} bold={true} />
                        <label label={`${email.sender}  •  ${email.date}`} />
                    </box>
                ))}
            </box>
        </scrolledwindow>
    );
}