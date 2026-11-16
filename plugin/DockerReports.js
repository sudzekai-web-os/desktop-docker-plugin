.pragma library
.import "DockerPresentation.js" as Display

function field(label, value) {
    return { label, value }
}

function log(data) {
    return data ? [field("Вывод", data)] : []
}

function exec(data) {
    return [field("Код выхода", data.exitCode)].concat(log(data.output))
}

function top(data) {
    const titles = (data.Titles || []).join(" · ")
    return Array.from(data.Processes || [], row => field(titles, row.join(" · ")))
}

function changes(data) {
    const kinds = ["Изменён", "Добавлен", "Удалён"]
    return Array.from(data || [], change => field(kinds[change.Kind] || "Изменение", change.Path))
}

function stats(data) {
    const cpu = data.cpu_stats || {}
    const prev = data.precpu_stats || {}
    const used = cpu.cpu_usage?.total_usage - prev.cpu_usage?.total_usage
    const total = cpu.system_cpu_usage - prev.system_cpu_usage
    const count = cpu.online_cpus || cpu.cpu_usage?.percpu_usage?.length || 1
    const percent = total > 0 && used >= 0 ? (100 * count * used / total).toFixed(1) + " %" : "—"
    const result = [field("CPU", percent), field("Оперативная память", Display.bytes(data.memory_stats?.usage)),
        field("Лимит памяти", Display.bytes(data.memory_stats?.limit))]
    for (const name in data.networks || {}) {
        const network = data.networks[name]
        result.push(field(name, "Получено " + Display.bytes(network.rx_bytes) + " · Отправлено " + Display.bytes(network.tx_bytes)))
    }
    return result
}

function image(data) {
    return [field("Идентификатор", data.Id), field("Теги", (data.RepoTags || []).join(", ")),
        field("Архитектура", data.Architecture), field("ОС", data.Os), field("Размер", Display.bytes(data.Size)),
        field("Создан", Display.date(data.Created))]
}

function layers(data) {
    return Array.from(data || [], item => field(Display.date(item.Created) + " · " + Display.bytes(item.Size), item.CreatedBy))
}

function progress(data) {
    return Array.from(data || [], item => field(item.id || "Docker", String(item.stream || item.status || item.aux?.ID || "").trim()))
        .filter(item => item.value)
}

function removedImages(data) {
    return Array.from(data || [], item => field(item.Deleted ? "Удалён" : "Снят тег", item.Deleted || item.Untagged))
}

function pruned(data) {
    return [field("Освобождено", Display.bytes(data.SpaceReclaimed))].concat(
        removedImages(data.ImagesDeleted), Array.from(data.VolumesDeleted || [], name => field("Удалён том", name)))
}

function network(data) {
    return [field("Идентификатор", data.Id), field("Драйвер", data.Driver), field("Область", data.Scope),
        field("Подсети", Array.from(data.IPAM?.Config || [], item => item.Subnet).filter(Boolean).join(", ") || "—"),
        field("Контейнеры", Object.values(data.Containers || {}).map(container => container.Name).join(", ") || "—")]
}

function volume(data) {
    return [field("Драйвер", data.Driver), field("Путь", data.Mountpoint), field("Область", data.Scope), field("Создан", Display.date(data.Created))]
}

function version(data) {
    return [field("Docker Engine", data.Version), field("API", data.ApiVersion), field("ОС", data.Os),
        field("Архитектура", data.Arch), field("Ядро", data.KernelVersion)]
}

function events(data) {
    return Array.from(data || [], item => field(Display.date(item.time), [item.Type, item.Action, item.Actor?.Attributes?.name || item.Actor?.ID].filter(Boolean).join(" · ")))
}

function disk(data) {
    return [field("Слои образов", Display.bytes(data.LayersSize)),
        field("Образы", data.Images?.length || 0), field("Контейнеры", data.Containers?.length || 0),
        field("Тома", data.Volumes?.length || 0), field("Кэш сборки", Display.bytes((data.BuildCache || []).reduce((size, item) => size + (item.Size || 0), 0)))]
}
