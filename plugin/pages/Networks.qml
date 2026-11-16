import QtQuick
import "../components"
import "../DockerActions.js" as Actions
import "../DockerReports.js" as Reports

DockerResourcePage {
    resource: "networks"
    identify: item => item.Id
    unpack: data => data || []
    describe: Reports.network
    actions: Actions.network
    createAction: Actions.createResource("networks", "Создать сеть")
}
