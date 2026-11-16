.pragma library

function imageChoices(images) {
    const labels = new Set()
    const choices = []
    for (const image of Array.from(images || [])) {
        const tags = Array.from(image.RepoTags || []).filter(tag => tag !== "<none>:<none>")
        for (const reference of tags.length ? tags : image.Id ? [image.Id] : []) {
            if (labels.has(reference))
                continue
            labels.add(reference)
            choices.push({ label: tags.length ? reference : "Без тега · " + shortId(reference), reference })
        }
    }
    return choices
}

function shortId(id) {
    return String(id || "").replace(/^sha256:/, "").slice(0, 12)
}

function imageName(image) {
    const tags = Array.from(image.RepoTags || []).filter(tag => tag !== "<none>:<none>")
    return tags.length ? tags.join(", ") : "Без тега · " + shortId(image.Id)
}

function bytes(size) {
    if (typeof size !== "number" || size < 0)
        return "—"
    if (size < 1024)
        return size + " Б"
    if (size < 1024 * 1024)
        return (size / 1024).toFixed(1) + " КБ"
    if (size < 1024 * 1024 * 1024)
        return (size / (1024 * 1024)).toFixed(1) + " МБ"
    return (size / (1024 * 1024 * 1024)).toFixed(1) + " ГБ"
}

function date(value) {
    if (!value)
        return "—"
    const time = new Date(typeof value === "number" ? value * 1000 : value)
    return Number.isNaN(time.getTime()) ? "—" : time.toISOString().slice(0, 19).replace("T", " ") + " UTC"
}

function status(value) {
    const labels = { running: "Запущен", exited: "Остановлен", created: "Создан",
        paused: "Приостановлен", restarting: "Перезапускается", dead: "Завершён с ошибкой" }
    return labels[value] || value || "—"
}

function ports(portsByName) {
    const result = []
    for (const port in portsByName || {}) {
        const bindings = Array.from(portsByName[port] || [])
        if (!bindings.length)
            result.push(port)
        else
            for (const binding of bindings)
                result.push((binding.HostIp || "•") + ":" + binding.HostPort + " → " + port)
    }
    return result
}
