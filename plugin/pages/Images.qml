import QtQuick
import "../components"
import "../DockerActions.js" as Actions
import "../DockerReports.js" as Reports
import "../DockerPresentation.js" as Display
import "../DockerOperations.js" as Api

DockerResourcePage {
    resource: "images/json"
    identify: item => item.Id
    unpack: data => data || []
    describe: Reports.image
    rowLabel: Display.imageName
    rowDescription: item => Display.bytes(item.Size) + " · " + Display.date(item.Created)
    inspectionPath: item => "/docker/" + Api.resource("images", item.Id.replace(/^sha256:/, ""), "json")
    actions: (id, item) => Actions.image(item)
    toolbarActions: Actions.imageToolbar()
}
