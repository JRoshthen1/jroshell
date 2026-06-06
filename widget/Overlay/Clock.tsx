import { Gtk } from "ags/gtk4";
import { createPoll } from "ags/time";

export default function Clock() {
    const time = createPoll("", 1000, `date "+%H:%M:%S"`);
    const date = createPoll("", 1000, `date "+%A, %B %d"`);

    return (
        <box
            orientation={Gtk.Orientation.VERTICAL} 
            hexpand={true} 
            vexpand={true} 
            halign={Gtk.Align.FILL} 
            valign={Gtk.Align.FILL} 
            cssClasses={["grid-card"]}
        >

            <box 
                orientation={Gtk.Orientation.VERTICAL} 
                hexpand={true} 
                vexpand={true} 
                halign={Gtk.Align.FILL} 
                valign={Gtk.Align.CENTER} 
            >
                <label label={date} halign={Gtk.Align.CENTER} class="clock-date" />
                <label label={time} halign={Gtk.Align.CENTER} valign={Gtk.Align.CENTER} class="clock-time" />
            </box>
        </box>

    );
}