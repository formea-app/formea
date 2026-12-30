import Anthropic from '@anthropic-ai/sdk'
import { MODEL, type AiDeps, type ModelCall } from './ai_handler'

export function depsFromEnv(env: NodeJS.ProcessEnv = process.env): AiDeps {
  const backend = env.AMPLIFY_BACKEND_URL
  const publishable = env.AMPLIFY_BACKEND_PUBLISHABLE_KEY
  const key = env.ANTHROPIC_API_KEY

  const rpc: AiDeps['rpc'] = async (fn, body, bearer) => {
    if (!backend || !publishable) return { status: 503, json: null }
    const answer = await fetch(`${backend}/rest/rpc/${fn}`, {
      method: 'POST',
      headers: {
        apikey: publishable,
        authorization: `Bearer ${bearer}`,
        'content-type': 'application/json',
      },
      body: JSON.stringify(body),
      cache: 'no-store',
      signal: AbortSignal.timeout(10_000),
    })
    return { status: answer.status, json: await answer.json().catch(() => null) }
  }

  let model: ModelCall | null = null
  if (key) {
    const client = new Anthropic({ apiKey: key, timeout: 45_000, maxRetries: 1 })
    model = async ({ system, prompt, maxTokens, effort, schema }) => {
      const message = await client.messages.create({
        model: MODEL,
        max_tokens: maxTokens,
        output_config: schema ? { effort, format: { type: 'json_schema', schema } } : { effort },
        system,
        messages: [{ role: 'user', content: prompt }],
      })
      let text = ''
      for (const block of message.content) if (block.type === 'text') text += block.text
      return {
        text,
        inputTokens: message.usage.input_tokens,
        outputTokens: message.usage.output_tokens,
        refused: message.stop_reason === 'refusal',
      }
    }
  }
  return { rpc, model }
}
