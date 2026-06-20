pragma Singleton
import Quickshell
// from https://github.com/end-4/dots-hyprland GPL-3.0 license 

Singleton {
    id: root

    function getFirstDayOfWeek(date, firstDay = 1) {
        const d = new Date(date); // Copy
        const day = d.getDay();   // 0 = Sunday, 1 = Monday, ..., 6 = Saturday

        // Calculate difference to firstDay
        const diff = (day - firstDay + 7) % 7;
        d.setDate(d.getDate() - diff);
        return d;
    }

    function sameDate(d1, d2) {
        return (d1.getFullYear() === d2.getFullYear() && d1.getMonth() === d2.getMonth() && d1.getDate() === d2.getDate());
    }

    function getIthDayDateOfSameWeek(date, i, firstDay = 1) {
        const firstDayDate = root.getFirstDayOfWeek(date, firstDay);
        const targetDate = new Date(firstDayDate);
        targetDate.setDate(firstDayDate.getDate() + i);
        return targetDate;
    }
    function niceFormatDate(dateStr) {
        if (!dateStr) return "";
        const d = new Date(dateStr);
        if (isNaN(d.getTime())) return dateStr;
        const months = ["Jan","Feb","Mar","Apr","May","Jun",
                        "Jul","Aug","Sep","Oct","Nov","Dec"];
        const today = new Date();
        if (d.toDateString() === today.toDateString()) {
            const h = d.getHours(), m = d.getMinutes();
            const ampm = h >= 12 ? "PM" : "AM";
            const h12 = h % 12 || 12;
            return h12 + ":" + (m < 10 ? "0" + m : m) + " " + ampm;
        }
        return months[d.getMonth()] + " " + d.getDate();
    
    }
}
