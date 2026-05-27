import { Astal, Gtk } from "ags/gtk4";
import app from "ags/gtk4/app";
import Clock from "./Clock";
import CalendarWidget from "./CalendarWidget";
import LLMChat from "./LLMChat";
import EmailList from "./EmailList";

export default function Overlay() {
    const { TOP, LEFT, RIGHT, BOTTOM } = Astal.WindowAnchor;

    return (
        <window
            visible={false}
            focusable={true}
            name="overlay"
            class="Overlay"
            anchor={TOP | LEFT | RIGHT | BOTTOM}
            application={app}
            exclusivity={Astal.Exclusivity.NORMAL}
            keymode={Astal.Keymode.EXCLUSIVE}
        >
            <box orientation={Gtk.Orientation.VERTICAL} hexpand vexpand class="container">
                <box halign={Gtk.Align.CENTER}>
                    <Clock />
                </box>

                <box hexpand vexpand>
                    <box hexpand halign={Gtk.Align.FILL} valign={Gtk.Align.FILL}>
                        <CalendarWidget />
                    </box>
                </box>
                <box hexpand vexpand>
                    <box hexpand halign={Gtk.Align.FILL} valign={Gtk.Align.FILL}>
                        <EmailList />
                    </box>
                </box>

                <box hexpand vexpand>
                    <LLMChat />
                </box>
            </box>
        </window>
    );
}