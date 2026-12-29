// Desktop half: shows notify_phone messages from every connected server.
const plugin = require("@opencode/plugin")

module.exports = plugin.defineWindow((ctx) => {
  const Notifications = ctx.GetService("Notifications")
  ctx
    .GetService("Server")
    .OnEvent("rpc.notify-phone.sent", { allServers: true })
    .Connect(({ data, server }) => Notifications.Notify({ ...data, server, sound: true }))
})
