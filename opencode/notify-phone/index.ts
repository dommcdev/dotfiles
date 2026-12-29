// Exposes OpenCode's built-in notifications as a tool agents can call. Phones get a push;
// desktop apps get the "sent" event, which init.js shows.
const text = { type: "string" }
const rpc = {
  id: "notify-phone",
  methods: {},
  events: {
    sent: {
      schema: {
        type: "object",
        properties: { id: text, sessionId: text, title: text, body: text },
        required: ["id", "sessionId", "title", "body"],
        additionalProperties: false,
      },
    },
  },
}

export default {
  id: "notify-phone",
  async setup(ctx) {
    const { events } = await ctx.rpc.register(rpc, {})
    await ctx.tool.transform((editor) => {
      editor.add({
        name: "notify_phone",
        description:
          "Send a notification to the user's phone and computers through the OpenCode app. Tapping it opens this session. Use it when the user asks to be notified, or for something worth knowing partway through a long task. Don't use it just because you finished or have a question: OpenCode already notifies for those.",
        input: {
          type: "object",
          properties: {
            body: { type: "string", description: "The message, one or two short sentences" },
            title: { type: "string", description: "Defaults to the session title" },
          },
          required: ["body"],
          additionalProperties: false,
        },
        options: { codemode: false },
        execute: async (input, { sessionID }) => {
          const { body } = input
          const title = input.title ?? (await ctx.session.get({ sessionID })).title ?? "OpenCode"
          const id = crypto.randomUUID()
          await events.emit("sent", { id, sessionId: sessionID, title, body })
          await ctx.experimental.push.send({ id, sessionID, title, body, attention: true })
          return { content: "Sent" }
        },
      })
    })
  },
}
