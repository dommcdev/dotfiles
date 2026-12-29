// Exposes OpenCode's built-in phone notifications as a tool agents can call.
export default {
  id: "notify-phone",
  async setup(ctx) {
    await ctx.tool.transform((editor) => {
      editor.add({
        name: "notify_phone",
        description:
          "Send a notification to the user's phone through the OpenCode app. Tapping it opens this session. Use it when the user asks to be notified, or for something worth knowing partway through a long task. Don't use it just because you finished or have a question: OpenCode already notifies for those.",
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
        execute: async ({ body, title }, { sessionID }) => {
          await ctx.experimental.push.send({ id: crypto.randomUUID(), sessionID, title, body, attention: true })
          return { content: "Sent" }
        },
      })
    })
  },
}
