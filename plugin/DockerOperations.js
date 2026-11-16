.pragma library

function request(method, path, query, body) {
    const parameters = Object.keys(query || {}).map(key => encodeURIComponent(key) + "=" + encodeURIComponent(query[key]))
    return { method, path: "/docker/" + path + (parameters.length ? "?" + parameters.join("&") : ""), body }
}

function resource(kind, id, action) {
    return kind + "/" + encodeURIComponent(id) + (action ? "/" + action : "")
}

function field(label, value, multiline, optional) {
    return { label, value, multiline, optional }
}
