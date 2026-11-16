.pragma library

function container(id, action) {
    return "/docker/containers/" + encodeURIComponent(id) + (action ? "/" + action : "")
}
