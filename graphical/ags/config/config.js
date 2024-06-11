const hyprland = await Service.import("hyprland")
const audio = await Service.import("audio")

import { Shade } from "./shade.js"
import { NotificationPopups } from "./notificationPopups.js"

/*const Shade = Widget.Window({
    name: "mpris",
    class_name: "mpris",
    anchor: ["bottom", "right"],
    margins: [0, 20, 20, 0],
    child: Media(),
})*/

// Likely even better way of doing this, but at least now it's not using shell
const date = Variable("", {
    poll: [1000, () => {
        const now = new Date();
        const hours = (now.getHours() % 12) || 12; // Convert 0 to 12
        const period = now.getHours() >= 12 ? 'PM' : 'AM';
        const minutes = now.getMinutes().toString().padStart(2, '0');
        return `${hours}:${minutes} ${period}, ${now.toLocaleString('default', { month: 'short' })} ${now.getDate()}  `;
    }],
});


function Workspaces(monitor) {
    const activeId = hyprland.active.workspace.bind("id")
    const workspaces = hyprland.bind("workspaces")
        .as(ws => ws.filter(({ id }) => {
             return id > monitor*10 && id <= (monitor+1)*10
        }).map(({ id }) => Widget.Button({
            on_clicked: () => hyprland.messageAsync(`dispatch workspace ${id}`),
            child: Widget.Label(`${id}`),
            class_name: activeId.as(i => `${i === id ? "focused" : ""}`),
        })))

    return Widget.Box({
        class_name: "workspaces",
        children: workspaces,
    })
}

function ClientTitle() {
    return Widget.Label({
        class_name: "client-title",
        label: hyprland.active.client.bind("title"),
    })
}


function Clock() {
    return Widget.Label({
        class_name: "clock",
        label: date.bind(),
    })
}

function ShadeToggle() {
    const icons = {
        101: "overamplified",
        67: "high",
        34: "medium",
        1: "low",
        0: "muted",
    }

    function getIcon() {
        const icon = audio.speaker.is_muted ? 0 : [101, 67, 34, 1, 0].find(
            threshold => threshold <= audio.speaker.volume * 100)

        return `audio-volume-${icons[icon]}-symbolic`
    }

    const icon = Widget.Icon({
        icon: Utils.watch(getIcon(), audio.speaker, getIcon),
    })

    return Widget.Button({
        class_name: "test",
        child: icon,
        on_clicked: () => App.toggleWindow("mpris"),
    })
}

// layout of the bar
function Left(monitor) {
    return Widget.Box({
        spacing: 8,
        children: [
            Workspaces(monitor),
        ],
    })
}

function Center() {
    return Widget.Box({
        spacing: 8,
        children: [
            ClientTitle(),
        ],
    })
}

function Right() {
    return Widget.Box({
        hpack: "end",
        spacing: 8,
        children: [
            ShadeToggle(),
            Clock(),
        ],
    })
}

function Bar(monitor = 0) {
    return Widget.Window({
        name: `bar-${monitor}`, // name has to be unique
        class_name: "bar",
        monitor,
        anchor: ["top", "left", "right"],
        margins: [4, 8, 0, 8],
        exclusivity: "exclusive",
        child: Widget.CenterBox({
            start_widget: Left(monitor),
            center_widget: Center(),
            end_widget: Right(),
        }),
    })
}

App.config({
    style: "./style.css",
    windows: [
        Bar(0),
        Bar(1),
        Shade,
        NotificationPopups(1),
    ],
})

export { }
