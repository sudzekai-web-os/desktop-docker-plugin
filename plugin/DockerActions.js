.pragma library
.import "DockerOperations.js" as Api
.import "DockerReports.js" as Report

function action(title, request, options) {
    return Object.assign({ title, request, readOnly: !!options?.report && !options?.fields && !options?.confirm && !options?.refresh }, options || {})
}

function container(id, name, state) {
    const running = state === "running"
    const paused = state === "paused"
    const selected = (method, operation, query, body) => Api.request(method, Api.resource("containers", id, operation), query, body)
    return [
        action("Перезапустить", () => selected("POST", "restart"), { refresh: true, enabled: running }),
        action("Принудительно остановить", () => selected("POST", "kill"),
            { confirm: "Принудительно остановить контейнер?", refresh: true, enabled: running }),
        action("Приостановить", () => selected("POST", "pause"), { refresh: true, enabled: running }),
        action("Возобновить", () => selected("POST", "unpause"), { refresh: true, enabled: paused }),
        action("Переименовать", values => selected("POST", "rename", { name: values[0] }),
            { fields: [Api.field("Новое имя", name)], refresh: true }),
        action("Логи", () => selected("GET", "logs"), { report: Report.log }),
        action("Метрики", () => selected("GET", "stats"), { report: Report.stats, enabled: running }),
        action("Процессы", () => selected("GET", "top"), { report: Report.top, enabled: running }),
        action("Изменения файлов", () => selected("GET", "changes"), { report: Report.changes }),
        action("Выполнить команду", values => {
            const args = values[1] ? values[1].split("\n") : []
            return selected("POST", "exec", null, { cmd: [values[0]].concat(args) })
        }, { fields: [Api.field("Исполняемый файл"), Api.field("Аргументы, по одному на строку (необязательно)", "", true, true)],
            report: Report.exec, enabled: running })
    ]
}

function imageToolbar() {
    return [
        action("Скачать образ", values => Api.request("POST", "images/pull", { image: values[0] }),
            { fields: [Api.field("Образ, например alpine:latest")], report: Report.progress, refresh: true }),
        action("Собрать из Dockerfile", values => Api.request("POST", "images/build", { image: values[0] }, { dockerfile: values[1] }),
            { fields: [Api.field("Имя и тег образа"), Api.field("Dockerfile", "", true)], report: Report.progress, refresh: true }),
        action("Очистить неиспользуемые образы", () => Api.request("POST", "images/prune"),
            { confirm: "Удалить неиспользуемые образы?", report: Report.pruned, refresh: true })
    ]
}

function image(item) {
    const id = item.Id
    const tags = Array.from(item.RepoTags || []).filter(tag => tag !== "<none>:<none>")
    const path = operation => Api.resource("images", id.replace(/^sha256:/, ""), operation)
    return [
        action("Сведения об образе", () => Api.request("GET", path("json")), { report: Report.image }),
        action("История слоёв", () => Api.request("GET", path("history")), { report: Report.layers }),
        action("Создать тег", values => Api.request("POST", "images/tag", { image: id, repo: values[0], tag: values[1] }),
            { fields: [Api.field("Репозиторий"), Api.field("Тег")], refresh: true }),
        tags.length ? action("Удалить тег", values => Api.request("DELETE", path(), { reference: values[0] }),
            {
                fields: [{ label: "Тег образа", choices: tags }],
                confirm: "При удалении последнего тега Docker может удалить образ.",
                button: "Удалить", report: Report.removedImages, refresh: true
            }) : action("Удалить образ", () => Api.request("DELETE", path()),
            { confirm: "Удалить выбранный образ?", button: "Удалить", report: Report.removedImages, refresh: true })
    ]
}

function createResource(kind, label) {
    return action(label, values => Api.request("POST", kind + "/create", null, { name: values[0] }),
        { fields: [Api.field("Имя")], refresh: true })
}

function removeResource(kind, id, label) {
    return action(label, () => Api.request("DELETE", Api.resource(kind, id)), { confirm: label + "?", refresh: true })
}

function network(id) {
    const member = (title, operation) => action(title,
        values => Api.request("POST", Api.resource("networks", id, operation), null, { container: values[0] }),
        { fields: [Api.field("Имя или ID контейнера")], refresh: true })
    return [member("Подключить контейнер", "connect"), member("Отключить контейнер", "disconnect"),
        removeResource("networks", id, "Удалить сеть")]
}

function volume(id) {
    return [removeResource("volumes", id, "Удалить том")]
}

function pruneVolumes() {
    return action("Очистить неиспользуемые тома", () => Api.request("POST", "volumes/prune"),
        { confirm: "Удалить неиспользуемые тома?", report: Report.pruned, refresh: true })
}

function monitoring() {
    return [
        action("Версия Docker", () => Api.request("GET", "version"), { report: Report.version }),
        action("Проверить соединение", () => Api.request("GET", "ping"), { report: data => [{ label: "Ответ Docker Engine", value: data }] }),
        action("События Docker за 30 секунд", () => Api.request("GET", "events"), { report: Report.events, live: true }),
        action("Использование диска", () => Api.request("GET", "df"), { report: Report.disk })
    ]
}
