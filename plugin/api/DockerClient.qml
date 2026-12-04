import linctrl_desktop
import "../DockerApi.js" as Api

AppRequest {
    function listContainers(completed) {
        return send("GET", "/docker/containers/json", null, completed)
    }

    function inspectContainer(id, completed) {
        return send("GET", Api.container(id, "json"), null, completed)
    }

    function createContainer(body, completed) {
        return send("POST", "/docker/containers/create", body, completed)
    }

    function startContainer(id, completed) {
        return send("POST", Api.container(id, "start"), null, completed)
    }

    function stopContainer(id, completed) {
        return send("POST", Api.container(id, "stop"), null, completed)
    }

    function deleteContainer(id, completed) {
        return send("DELETE", Api.container(id), null, completed)
    }

    function listImages(completed) {
        return send("GET", "/docker/images/json", null, completed)
    }

    function engineInfo(completed) {
        return send("GET", "/docker/info", null, completed)
    }
}
