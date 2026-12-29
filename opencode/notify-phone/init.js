// Desktop half: shows notify_phone messages. The app runs one copy per connected server,
// and each copy only listens to the server it came from.
const plugin = require("@opencode/plugin")

module.exports = plugin.defineWindow((ctx) => {
  const Notifications = ctx.GetService("Notifications")
  const Server = ctx.GetService("Server")
  const listen = (server) =>
    Server.OnEvent("rpc.notify-phone.sent", server && { server }).Connect(({ data }) =>
      Notifications.Notify({ ...data, server, sound: true }),
    )
  try {
    listen("local")
  } catch {
    listen() // Loaded from a remote server: it can't name one, and defaults to its own
  }
})
