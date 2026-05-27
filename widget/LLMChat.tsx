import { Gtk } from "ags/gtk4";
import { createState, createEffect } from "ags";
import Pango from "gi://Pango";
import { streamCompletion, type Message } from "../lib/llm";

function MessageLabel(msg: Message) {
    const label = new Gtk.Label({
        label: msg.content || (msg.role === "assistant" ? "▋" : ""),
        wrap: true,
        wrap_mode: Pango.WrapMode.WORD_CHAR,
        xalign: msg.role === "user" ? 1 : 0,
        halign: msg.role === "user" ? Gtk.Align.END : Gtk.Align.START,
        selectable: true,
        use_markup: false,
        max_width_chars: 60,
    });
    label.add_css_class("message");
    label.add_css_class(msg.role);
    return label;
}

export default function LLMChat() {
    const [messages, setMessages] = createState<Message[]>([]);
    const [input, setInput] = createState("");
    const [loading, setLoading] = createState(false);

    let scrolled: Gtk.ScrolledWindow | undefined;
    let messagesBox: Gtk.Box | undefined;

    const scrollToBottom = () => {
        if (!scrolled) return;
        const adj = scrolled.vadjustment;
        adj.value = adj.upper - adj.page_size;
    };

    // --- fixed effect ---
    createEffect(() => {
        const msgs = messages();              // always read the reactive state
        if (!messagesBox) return;             // can't update yet, but dependency is now tracked

        // clear
        let child = messagesBox.get_first_child();
        while (child) {
            const next = child.get_next_sibling();
            messagesBox.remove(child);
            child = next;
        }
        // rebuild from msgs (we already have the array, no need to call messages() again)
        for (const msg of msgs) {
            messagesBox.append(MessageLabel(msg));
        }
        scrollToBottom();
    });

    const send = async () => {
        const text = input().trim();
        if (!text || loading()) return;

        const userMsgs: Message[] = [...messages(), { role: "user", content: text }];
        setMessages([...userMsgs, { role: "assistant", content: "" }]);
        setInput("");
        setLoading(true);

        await streamCompletion(
            userMsgs,
            (chunk) => {
                const all = messages();
                const last = all[all.length - 1];
                setMessages([...all.slice(0, -1), { ...last, content: last.content + chunk }]);
            },
            () => setLoading(false),
            (err) => {
                const all = messages();
                setMessages([...all.slice(0, -1), { role: "assistant", content: `⚠ ${err}` }]);
                setLoading(false);
            },
        );
    };

    return (
        <box orientation={Gtk.Orientation.VERTICAL} hexpand vexpand cssClasses={["llm-chat"]}>
            <scrolledwindow
                hexpand
                vexpand
                onRealize={(self: Gtk.ScrolledWindow) => { scrolled = self; }}
            >
                <box
                    orientation={Gtk.Orientation.VERTICAL}
                    hexpand
                    spacing={6}
                    cssClasses={["messages"]}
                    onRealize={(self: Gtk.Box) => { messagesBox = self; }}
                />
            </scrolledwindow>

            <box spacing={6} cssClasses={["input-row"]}>
                <entry
                    hexpand
                    placeholderText="Message..."
                    text={input()}
                    sensitive={!loading()}
                    onChanged={(self) => setInput(self.text)}
                    onActivate={send}
                    onRealize={(self) => self.grab_focus()}
                />
                <button
                    cssClasses={loading() ? ["loading"] : []}
                    label={loading() ? "…" : "Send"}
                    sensitive={!loading()}
                    onClicked={send}
                />
            </box>
        </box>
    );
}