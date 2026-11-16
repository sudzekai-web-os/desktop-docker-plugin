import QtQuick
import "../components"
import "../DockerActions.js" as Actions
import "../DockerReports.js" as Reports

DockerResourcePage {
    resource: "volumes"
    identify: item => item.Name
    unpack: data => data.Volumes || []
    describe: Reports.volume
    actions: Actions.volume
    createAction: Actions.createResource("volumes", "Создать том")
    extraAction: Actions.pruneVolumes()
}
