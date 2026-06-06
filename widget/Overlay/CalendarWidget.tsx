import { Gtk } from "ags/gtk4";

export default function CalendarWidget() {
    const calendar = new Gtk.Calendar({
        vexpand: true,
        hexpand: true,
    });
    calendar.add_css_class("calendar-widget");
    calendar.add_css_class("grid-card");

    // Wrap in a box to ensure proper expansion and alignment
    const container = new Gtk.Box({
        orientation: Gtk.Orientation.VERTICAL,
        hexpand: false,
        vexpand: true,
    });
    container.append(calendar);
    container.add_css_class("calendar-container");
    return container;
}