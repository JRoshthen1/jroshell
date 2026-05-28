import { Gtk } from "ags/gtk4";

export default function CalendarWidget() {
    const calendar = new Gtk.Calendar();
    calendar.set_hexpand(true);
    calendar.set_vexpand(true);
    calendar.add_css_class("calendar-widget");
    calendar.add_css_class("grid-card");

    // Wrap in a box to ensure proper expansion and alignment
    const container = new Gtk.Box({
        orientation: Gtk.Orientation.VERTICAL,
        hexpand: true,
        vexpand: true,
    });
    container.append(calendar);
    container.add_css_class("calendar-container");
    return container;
}