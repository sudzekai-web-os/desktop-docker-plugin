import linctrl
import "../DockerApi.js" as Api

PluginRequest {
    function listContainers(completed) {
        return send("GET", "/docker/containers/json", {}, completed)
    }

    function inspectContainer(id, completed) {
        return send("GET", Api.container(id, "json"), {}, completed)
    }

    function createContainer(body, completed) {
        return send("POST", "/docker/containers/create", body, completed)
    }

    function startContainer(id, completed) {
        return send("POST", Api.container(id, "start"), {}, completed)
    }

    function stopContainer(id, completed) {
        return send("POST", Api.container(id, "stop"), {}, completed)
    }

    function deleteContainer(id, completed) {
        return send("DELETE", Api.container(id), {}, completed)
    }

    function listImages(completed) {
        return send("GET", "/docker/images/json", {}, completed)
    }

    function engineInfo(completed) {
        return send("GET", "/docker/info", {}, completed)
    }
}
