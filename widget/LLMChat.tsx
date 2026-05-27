import { Gtk } from "ags/gtk4";
import { createState, createEffect } from "ags";
import Pango from "gi://Pango";
import { streamCompletion, type Message } from "../lib/llm";

function MessageLabel(msg: Message) {
    let displayContent = msg.content;
    if (msg.role === "assistant" && !displayContent) {
        displayContent = "⟳";
    }
    const label = new Gtk.Label({
        label: displayContent,
        wrap: true,
        wrap_mode: Pango.WrapMode.WORD_CHAR,
        selectable: true,
        use_markup: false,
        max_width_chars: 70,
    });
    label.add_css_class("message");
    label.add_css_class(msg.role);
    if (msg.role === "assistant" && !msg.content) {
        label.add_css_class("thinking");
    }
    return label;
}

function EmptyStateContent() {
    const box = new Gtk.Box({
        orientation: Gtk.Orientation.VERTICAL,
        halign: Gtk.Align.CENTER,
        valign: Gtk.Align.CENTER,
        hexpand: true,
        vexpand: true,
        cssClasses: ["empty-state"],
    });

    const picture = Gtk.Picture.new_for_filename("assets/ai-assistant.svg");

    const title = new Gtk.Label({ label: "AI Assistant", cssClasses: ["empty-title"] });
    const subtitle = new Gtk.Label({ label: "What do you need?", cssClasses: ["empty-subtitle"] });
    box.append(picture);
    box.append(title);
    box.append(subtitle);
    return box;
}

export default function LLMChat() {
    const [messages, setMessages] = createState<Message[]>([]);
    const [input, setInput] = createState("");
    const [loading, setLoading] = createState(false);

    let scrolled: Gtk.ScrolledWindow | undefined;
    let messagesBox: Gtk.Box | undefined;
    let stack: Gtk.Stack | undefined;
    let entryRef: Gtk.Entry | undefined;

    const scrollToBottom = () => {
        if (!scrolled) return;
        const adj = scrolled.vadjustment;
        adj.value = adj.upper - adj.page_size;
    };

    // Update messages box and stack visibility when messages change
    createEffect(() => {
        const msgs = messages();
        if (!messagesBox) return;

        // Clear existing messages
        let child = messagesBox.get_first_child();
        while (child) {
            const next = child.get_next_sibling();
            messagesBox.remove(child);
            child = next;
        }

        // Add current messages
        for (const msg of msgs) {
            const rowBox = new Gtk.Box({
                orientation: Gtk.Orientation.HORIZONTAL,
                hexpand: true,
                cssClasses: ["message-row", msg.role],
            });
            
            const msgLabel = MessageLabel(msg);
            if (msg.role === "user") {
                rowBox.set_halign(Gtk.Align.END);
                rowBox.append(msgLabel);
            } else {
                rowBox.set_halign(Gtk.Align.START);
                rowBox.append(msgLabel);
            }
            messagesBox.append(rowBox);
        }
        scrollToBottom();

        // Switch stack page
        if (stack) {
            stack.set_visible_child_name(msgs.length === 0 ? "empty" : "chat");
        }
    });


    const send = async () => {
        const text = input().trim();
        if (!text || loading()) return;

        const userMsgs: Message[] = [...messages(), { role: "user", content: text }];
        setMessages([...userMsgs, { role: "assistant", content: "" }]);
        setInput("");

        // Force‑clear the entry widget to work around the binding glitch
        entryRef?.set_text("");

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
        <box orientation={Gtk.Orientation.VERTICAL} vexpand={true} hexpand={true} cssClasses={["llm-chat", "grid-card"]}>
            <scrolledwindow
                vexpand={true}
                hexpand={true}
                cssClasses={["chat-scroll"]}
                onRealize={(self: Gtk.ScrolledWindow) => { scrolled = self; }}
            >
                <stack
                    transition_type={Gtk.StackTransitionType.CROSSFADE}
                    onRealize={(self: Gtk.Stack) => {
                        stack = self;
                        // Add empty state page
                        const emptyPage = EmptyStateContent();
                        self.add_named(emptyPage, "empty");
                        // Add chat page
                        const chatBox = new Gtk.Box({
                            orientation: Gtk.Orientation.VERTICAL,
                            spacing: 10,
                            cssClasses: ["messages"],
                        });
                        self.add_named(chatBox, "chat");
                        messagesBox = chatBox;
                        // Start with empty state visible
                        self.set_visible_child_name("empty");
                    }}
                />
            </scrolledwindow>

            <box spacing={10} cssClasses={["input-row"]}>
                <entry
                    hexpand={true}
                    placeholderText="Ask me anything..."
                    text={input()}
                    sensitive={!loading()}
                    cssClasses={["chat-input"]}
                    onChanged={(self) => setInput(self.text)}
                    onActivate={send}
                    onRealize={(self) => {
                        entryRef = self;
                        self.grab_focus();
                    }}
                />
                <button
                    cssClasses={loading() ? ["send-button", "loading"] : ["send-button"]}
                    label={loading() ? "⏳" : "➤"}
                    sensitive={!loading()}
                    onClicked={send}
                />
            </box>
        </box>
    );
}