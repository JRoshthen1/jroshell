import { Astal, Gtk } from "ags/gtk4";
import app from "ags/gtk4/app";
import Clock from "./Clock";
import CalendarWidget from "./CalendarWidget";
import LLMChat from "./LLMChat";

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
            <box halign={Gtk.Align.CENTER} hexpand={true}>
                <box 
                    cssClasses={["container"]} 
                    orientation={Gtk.Orientation.VERTICAL} 
                    spacing={24} 
                    widthRequest={1000}
                >
                    <Clock />

                    <box orientation={Gtk.Orientation.HORIZONTAL} spacing={24} hexpand vexpand>
                        <box hexpand vexpand cssClasses={["grid-card"]}>
                            <CalendarWidget />
                        </box>
                    </box>

                    <LLMChat />
                </box>
            </box>
        </window>
    );
}