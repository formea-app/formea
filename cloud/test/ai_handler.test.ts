import { describe, expect, it } from 'vitest'
import { continuation, handleAi, MAX_BODY_BYTES, MAX_INPUT_CHARS, MAX_OUTPUT_TOKENS, MODEL, OUTPUT_SCHEMA, type AiDeps, type TakeAnswer } from '../lib/ai_handler'

const TOKEN = 'eyJhbGciOiJFUzI1NiJ9.eyJzdWIiOiJ1MSJ9.signature-part'

function fakes(take: TakeAnswer | { status: number } = { ok: true, id: 7, plan: 'free', remaining: 4, max_input_chars: MAX_INPUT_CHARS, max_output_tokens: MAX_OUTPUT_TOKENS }) {
  const calls = { take: 0, model: 0, report: [] as unknown[], maxTokens: [] as number[], bearers: [] as string[], schemas: [] as unknown[] }
  const deps: AiDeps = {
    rpc: async (fn, body, bearer) => {
      calls.bearers.push(bearer)
      if (fn === 'ai_take') {
        calls.take++
        if ('status' in take) return { status: take.status, json: null }
        return { status: 200, json: take }
      }
      calls.report.push(body)
      return { status: 200, json: true }
    },
    model: async ({ maxTokens, schema }) => {
      calls.model++
      calls.maxTokens.push(maxTokens)
      calls.schemas.push(schema)
      return { text: schema ? '{"title":"t","nodes":[],"edges":[]}' : 'ok', inputTokens: 120, outputTokens: 40, refused: false }
    },
  }
  return { deps, calls }
}

function post(body: unknown, headers: Record<string, string> = { authorization: `Bearer ${TOKEN}` }) {
  const text = typeof body === 'string' ? body : JSON.stringify(body)
  return new Request('https://formea.test/api/ai', { method: 'POST', headers: { 'content-type': 'application/json', ...headers }, body: text })
}

describe('requests that never reach the model', () => {
  it('no sign-in token', async () => {
    const { deps, calls } = fakes()
    const res = await handleAi(post({ kind: 'create', prompt: 'x' }, {}), deps)
    expect(res.status).toBe(401)
    expect(calls.take + calls.model).toBe(0)
  })

  it('a token that is not a token', async () => {
    const { deps, calls } = fakes()
    const res = await handleAi(post({ kind: 'create', prompt: 'x' }, { authorization: 'Bearer <script>' }), deps)
    expect(res.status).toBe(401)
    expect(calls.take + calls.model).toBe(0)
  })

  it('a token the backend does not accept', async () => {
    const { deps, calls } = fakes({ status: 401 })
    const res = await handleAi(post({ kind: 'create', prompt: 'x' }), deps)
    expect(res.status).toBe(401)
    expect(calls.model).toBe(0)
  })

  it('a huge body, even when its length header lies', async () => {
    const { deps, calls } = fakes()
    const huge = JSON.stringify({ kind: 'create', prompt: 'a'.repeat(MAX_BODY_BYTES * 2) })
    const res = await handleAi(post(huge, { authorization: `Bearer ${TOKEN}`, 'content-length': '10' }), deps)
    expect(res.status).toBe(413)
    expect(calls.take + calls.model).toBe(0)
  })

  it('a prompt over the character ceiling spends no action', async () => {
    const { deps, calls } = fakes()
    const res = await handleAi(post({ kind: 'create', prompt: 'a'.repeat(MAX_INPUT_CHARS + 1) }), deps)
    expect(res.status).toBe(413)
    expect(calls.take + calls.model).toBe(0)
  })

  it('an unknown kind, an empty prompt and broken JSON', async () => {
    const { deps, calls } = fakes()
    expect((await handleAi(post({ kind: 'anything', prompt: 'x' }), deps)).status).toBe(400)
    expect((await handleAi(post({ kind: 'create', prompt: '   ' }), deps)).status).toBe(400)
    expect((await handleAi(post('{not json'), deps)).status).toBe(400)
    expect((await handleAi(post([1, 2]), deps)).status).toBe(400)
    expect(calls.take + calls.model).toBe(0)
  })

  it('each refusal from the database maps to its answer and skips the model', async () => {
    for (const [reason, status] of [['needs_plus', 402], ['limit_reached', 402], ['slow_down', 429], ['busy', 503], ['paused', 503]] as const) {
      const { deps, calls } = fakes({ ok: false, reason })
      const res = await handleAi(post({ kind: 'create', prompt: 'x' }), deps)
      expect(res.status, reason).toBe(status)
      expect(await res.json()).toEqual({ error: reason })
      expect(calls.model, reason).toBe(0)
    }
  })

  it('no model key configured', async () => {
    const { deps, calls } = fakes()
    deps.model = null
    expect((await handleAi(post({ kind: 'create', prompt: 'x' }), deps)).status).toBe(503)
    expect(calls.take).toBe(0)
  })

  it('anything but POST', async () => {
    const { deps } = fakes()
    const res = await handleAi(new Request('https://formea.test/api/ai', { method: 'GET' }), deps)
    expect(res.status).toBe(405)
  })
})

describe('requests that reach the model stay inside the ceilings', () => {
  it('the request cannot pick the model or raise max_tokens', async () => {
    const { deps, calls } = fakes({ ok: true, id: 1, plan: 'plus', remaining: 1, max_input_chars: MAX_INPUT_CHARS, max_output_tokens: 1_000_000 })
    const res = await handleAi(post({ kind: 'create', prompt: 'x', model: 'claude-fable-5-2', max_tokens: 128000 }), deps)
    expect(res.status).toBe(200)
    expect(calls.maxTokens).toEqual([MAX_OUTPUT_TOKENS])
    expect(MODEL).toBe('claude-haiku-5-5')
  })

  it('a lower database ceiling wins over the code ceiling', async () => {
    const { deps, calls } = fakes({ ok: true, id: 1, plan: 'free', remaining: 1, max_input_chars: 10, max_output_tokens: 500 })
    expect((await handleAi(post({ kind: 'create', prompt: 'short' }), deps)).status).toBe(200)
    expect(calls.maxTokens).toEqual([500])
    expect((await handleAi(post({ kind: 'create', prompt: 'longer than ten' }), deps)).status).toBe(413)
    expect(calls.model).toBe(1)
  })

  it('reports the tokens with the caller’s own token, and returns what is left', async () => {
    const { deps, calls } = fakes()
    const res = await handleAi(post({ kind: 'complete', prompt: 'notes' }), deps)
    expect(await res.json()).toEqual({ text: 'ok', remaining: 4 })
    expect(calls.report).toEqual([{ call_id: 7, input_tokens: 120, output_tokens: 40 }])
    expect(new Set(calls.bearers)).toEqual(new Set([TOKEN]))
  })

  it('a model failure answers 503 and leaks nothing', async () => {
    const { deps } = fakes()
    deps.model = async () => {
      throw new Error('upstream said: key sk-ant-secret is invalid')
    }
    const res = await handleAi(post({ kind: 'create', prompt: 'x' }), deps)
    expect(res.status).toBe(503)
    expect(await res.text()).not.toContain('sk-ant')
  })
})

describe('structured answers', () => {
  it('create answers a diagram object in the fixed shape, never a schema from the request', async () => {
    const { deps, calls } = fakes()
    const res = await handleAi(post({ kind: 'create', prompt: 'web app', schema: { type: 'string' } }), deps)
    expect(await res.json()).toEqual({ data: { title: 't', nodes: [], edges: [] }, remaining: 4 })
    expect((calls.schemas[0] as { required: string[] }).required).toEqual(['title', 'nodes', 'edges'])
  })

  it('a picture and a shape get room to think; everything else stays at low effort', async () => {
    const { deps, calls } = fakes()
    const efforts: string[] = []
    const inner = deps.model!
    deps.model = async (args) => {
      efforts.push(args.effort)
      return inner(args)
    }
    await handleAi(post({ kind: 'create', prompt: 'a cat', draws: true }), deps)
    await handleAi(post({ kind: 'create', prompt: 'web app' }), deps)
    await handleAi(post({ kind: 'organize', prompt: '[1] a' }), deps)
    await handleAi(post({ kind: 'complete', prompt: 'a' }), deps)
    await handleAi(post({ kind: 'shape', prompt: 'ball valve' }), deps)
    expect(efforts).toEqual(['medium', 'low', 'low', 'low', 'medium'])
    expect(calls.model).toBe(5)
  })

  it('create offers pictures only to an app that says it draws them', async () => {
    const { deps, calls } = fakes()
    await handleAi(post({ kind: 'create', prompt: 'a heart', draws: true }), deps)
    await handleAi(post({ kind: 'create', prompt: 'a heart', draws: 'yes' }), deps)
    expect((calls.schemas[0] as { required: string[] }).required).toEqual(['title', 'drawing', 'nodes', 'edges'])
    expect((calls.schemas[1] as { required: string[] }).required).toEqual(['title', 'nodes', 'edges'])
    expect((calls.schemas[1] as { properties: Record<string, unknown> }).properties).not.toHaveProperty('drawing')
  })

  it('create can answer a picture: pen strokes from a fixed colour and width list', () => {
    const drawing = (OUTPUT_SCHEMA.create as { properties: { drawing: { items: Record<string, any> } } }).properties
      .drawing.items
    expect(drawing.required).toEqual(['d', 'color', 'width', 'fill'])
    expect(drawing.properties.fill.enum).toEqual(expect.arrayContaining(['none', 'yellow']))
    expect(drawing.additionalProperties).toBe(false)
    expect(drawing.properties.color.enum).toContain('red')
    expect(drawing.properties.width.enum).toEqual(['thin', 'medium', 'thick'])
  })

  it('shape answers one shape in the fixed shape, never a schema from the request', async () => {
    const { deps, calls } = fakes()
    deps.model = async ({ schema, system }) => {
      calls.schemas.push(schema)
      expect(system).toContain('100 by 100')
      return {
        text: '{"name":"Bomba","keywords":["bomba"],"parts":[{"d":"M10 50 H90","paint":"line"}],"ports":[],"label":"below","text":{"x":0,"y":0,"width":0,"height":0}}',
        inputTokens: 90,
        outputTokens: 60,
        refused: false,
      }
    }
    const res = await handleAi(post({ kind: 'shape', prompt: 'centrifugal pump', schema: { type: 'string' } }), deps)
    expect(res.status).toBe(200)
    expect(await res.json()).toMatchObject({ data: { name: 'Bomba', parts: [{ d: 'M10 50 H90', paint: 'line' }] }, remaining: 4 })
    const schema = calls.schemas[0] as { required: string[]; properties: Record<string, any> }
    expect(schema.required).toEqual(['name', 'keywords', 'parts', 'ports', 'label', 'text'])
    expect(schema.properties.parts.items.properties.paint.enum).toEqual(['body', 'line', 'solid'])
    expect(schema.properties.ports.items.properties.side.enum).toEqual(['n', 'e', 's', 'w'])
    expect(calls.take).toBe(1)
  })

  it('shape keeps the code ceilings, whatever the request says', async () => {
    const { deps, calls } = fakes()
    await handleAi(post({ kind: 'shape', prompt: 'a rack server', max_tokens: 100000, model: 'other' }), deps)
    expect(calls.maxTokens).toEqual([MAX_OUTPUT_TOKENS])
  })

  it('a structured answer cut short says so instead of passing broken JSON on', async () => {
    const { deps } = fakes()
    deps.model = async () => ({ text: '{"title":"t","nodes":[{"id"', inputTokens: 1, outputTokens: 4000, refused: false })
    const res = await handleAi(post({ kind: 'create', prompt: 'huge system' }), deps)
    expect(res.status).toBe(502)
    expect(await res.json()).toMatchObject({ error: 'incomplete' })
  })
})

describe('completing a text', () => {
  it('sends the note as content between marks, not as a message', async () => {
    const { deps } = fakes()
    const sent: string[] = []
    deps.model = async ({ prompt }) => {
      sent.push(prompt)
      return { text: 'by **reviewing** my notes', inputTokens: 1, outputTokens: 1, refused: false }
    }
    const res = await handleAi(post({ kind: 'complete', prompt: 'Study for the exam' }), deps)
    expect(sent).toEqual(['<text>Study for the exam</text>'])
    expect(await res.json()).toMatchObject({ text: 'by reviewing my notes', remaining: 4 })
  })

  it('drops Markdown marks and keeps the lines', () => {
    expect(continuation('Plan', '# Steps\n**One**: read\n- [ ] practise\n- [x] rest')).toBe('Steps\nOne: read\n- practise\n- rest')
  })

  it('drops the text when the answer repeats it, but not a longer word', () => {
    expect(continuation('Comprar pan', 'Comprar pan y leche')).toBe('y leche')
    expect(continuation('sol', 'solar y viento')).toBe('solar y viento')
  })

  it('leaves arithmetic and names with underscores alone', () => {
    expect(continuation('x', '2 * 3 * 4 = a_b_c')).toBe('2 * 3 * 4 = a_b_c')
  })
})
