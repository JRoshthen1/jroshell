import app from "ags/gtk4/app";
import style from "./style.scss";
import Overlay from "./widget/Overlay";

app.start({
    css: style,
    main() {
        // Add the window to the app's window list
        app.windows.push(Overlay());
    },
});