import QtQuick
import QtQuick.Window
import "../components"
import "../api"
import "../DockerPresentation.js" as Display
import "../DockerActions.js" as Actions
import "../DockerOperations.js" as Api

DockerResourcePage {
    id: root
    property bool unrestricted: false
    resource: "containers/json"
    identify: item => item.Id
    unpack: data => data || []
    rowLabel: item => String(item.Names?.[0] || Display.shortId(item.Id)).replace(/^\//, "")
    rowDescription: item => (item.Image || "") + " · " + Display.status(item.State)
    inspectionPath: item => "/docker/" + Api.resource("containers", item.Id, "json")
    describe: data => [
        {label: "Состояние", value: Display.status(data.State?.Status)},
        {label: "Образ", value: data.Config?.Image},
        {label: "Идентификатор", value: data.Id},
        {label: "Создан", value: Display.date(data.Created)},
        {label: "Команда", value: (data.Config?.Cmd || []).join(" ") || "По умолчанию для образа"},
        {label: "Порты", value: Display.ports(data.NetworkSettings?.Ports).join("\n") || "—"}
    ].concat((data.Mounts || []).map(mount => ({label: mount.RW ? "Чтение и запись" : "Только чтение", value: (mount.Source || mount.Name || "—") + " → " + mount.Destination})))
    actions: (id, item) => [
        Actions.action("Запустить", () => Api.request("POST", Api.resource("containers", id, "start")), {refresh: true, enabled: !["running", "paused", "restarting"].includes(item.State)}),
        Actions.action("Остановить", () => Api.request("POST", Api.resource("containers", id, "stop")), {refresh: true, enabled: item.State === "running"}),
        Actions.action("Удалить", () => Api.request("DELETE", Api.resource("containers", id)), {refresh: true, confirm: "Удалить контейнер «" + root.rowLabel(item) + "»?", button: "Удалить", enabled: !["running", "paused", "restarting"].includes(item.State)})
    ].concat(Actions.container(id, root.rowLabel(item), item.State))
    createLabel: "Создать контейнер"
    onCreateRequested: { mutation.error = ""; editor.start(); }
    DockerClient { id: mutation; webClient: root.webClient }
    CreateContainerDialog {
        id: editor
        transientParent: root.Window.window
        webClient: root.webClient
        unrestricted: root.unrestricted
        busy: mutation.busy
        serverError: mutation.error
        onSubmitted: body => mutation.createContainer(body, () => { editor.close(); root.load(); })
    }
}
