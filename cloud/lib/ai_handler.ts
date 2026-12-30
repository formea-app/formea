export const MODEL = 'claude-haiku-5-5'

export const MAX_BODY_BYTES = 64 * 1024

export const MAX_INPUT_CHARS = 24_000

export const MAX_OUTPUT_TOKENS = 8_000

export const KINDS = ['create', 'complete', 'organize', 'shape'] as const
export type Kind = (typeof KINDS)[number]

export type TakeAnswer =
  | { ok: true; id: number; plan: string; remaining: number; max_input_chars: number; max_output_tokens: number }
  | { ok: false; reason: string; plan?: string }

export type Effort = 'low' | 'medium'

export type ModelCall = (args: {
  system: string
  prompt: string
  maxTokens: number
  effort: Effort
  schema: Record<string, unknown> | null
}) => Promise<{ text: string; inputTokens: number; outputTokens: number; refused: boolean }>

export interface AiDeps {
  rpc: (fn: string, body: Record<string, unknown>, bearer: string) => Promise<{ status: number; json: unknown }>
  model: ModelCall | null
}

const DEFAULT_INSTRUCTIONS: Record<Kind, string> = {
  create:
    'You help people in Formea, an app for notebooks, whiteboards and engineering diagrams. ' +
    'For a picture, fill "drawing" with SVG paths in a 1000 by 1000 box, using absolute M, L, Q, C and Z commands, ' +
    'and leave "nodes" and "edges" empty. For a diagram, fill "nodes" (at most 40) and "edges" and leave "drawing" empty. ' +
    'Write labels in the language of the request.',
  complete:
    'You help people in Formea, an app for notebooks, whiteboards and engineering diagrams. ' +
    'Continue the text in the same style and language, without preamble.',
  organize:
    'You help people in Formea, an app for notebooks, whiteboards and engineering diagrams. ' +
    'The notes of a page come as numbered blocks. Group them into 2 to 6 titled sections, using every number exactly once. ' +
    'Write titles in the language of the notes.',
  shape:
    'You help people in Formea, an app for notebooks, whiteboards and engineering diagrams. ' +
    'Design one single-colour symbol in a 100 by 100 box, using absolute SVG path commands. Mark closed outlines as "body", ' +
    'strokes as "line" and small filled marks as "solid". Add "ports" where something connects. ' +
    'Write the name and keywords in the language of the request.',
}

const SYSTEM: Record<Kind, string> = {
  create: process.env.AI_INSTRUCTIONS_CREATE || DEFAULT_INSTRUCTIONS.create,
  complete: process.env.AI_INSTRUCTIONS_COMPLETE || DEFAULT_INSTRUCTIONS.complete,
  organize: process.env.AI_INSTRUCTIONS_ORGANIZE || DEFAULT_INSTRUCTIONS.organize,
  shape: process.env.AI_INSTRUCTIONS_SHAPE || DEFAULT_INSTRUCTIONS.shape,
}

const LEGACY_CREATE_SYSTEM =
  'You help people in Formea, an app for notebooks, whiteboards and engineering diagrams. ' +
  'Turn the request into a diagram with "nodes" (at most 40) and "edges". Write labels in the language of the request.'

export const OUTPUT_SCHEMA: Record<Kind, Record<string, unknown> | null> = {
  create: {
    type: 'object',
    additionalProperties: false,
    required: ['title', 'drawing', 'nodes', 'edges'],
    properties: {
      title: { type: 'string' },
      drawing: {
        type: 'array',
        items: {
          type: 'object',
          additionalProperties: false,
          required: ['d', 'color', 'width', 'fill'],
          properties: {
            d: { type: 'string' },
            color: {
              type: 'string',
              enum: ['black', 'gray', 'red', 'orange', 'yellow', 'green', 'blue', 'purple', 'pink', 'brown'],
            },
            width: { type: 'string', enum: ['thin', 'medium', 'thick'] },
            fill: {
              type: 'string',
              enum: ['none', 'black', 'gray', 'white', 'red', 'orange', 'yellow', 'green', 'blue', 'purple', 'pink', 'brown'],
            },
          },
        },
      },
      nodes: {
        type: 'array',
        items: {
          type: 'object',
          additionalProperties: false,
          required: ['id', 'label', 'shape', 'group'],
          properties: {
            id: { type: 'string' },
            label: { type: 'string' },
            shape: { type: 'string', enum: ['box', 'round', 'diamond', 'circle', 'cylinder', 'actor', 'cloud', 'note'] },
            group: { type: 'string' },
          },
        },
      },
      edges: {
        type: 'array',
        items: {
          type: 'object',
          additionalProperties: false,
          required: ['from', 'to', 'label'],
          properties: { from: { type: 'string' }, to: { type: 'string' }, label: { type: 'string' } },
        },
      },
    },
  },
  complete: null,
  organize: {
    type: 'object',
    additionalProperties: false,
    required: ['sections'],
    properties: {
      sections: {
        type: 'array',
        items: {
          type: 'object',
          additionalProperties: false,
          required: ['title', 'blocks'],
          properties: { title: { type: 'string' }, blocks: { type: 'array', items: { type: 'integer' } } },
        },
      },
    },
  },
  shape: {
    type: 'object',
    additionalProperties: false,
    required: ['name', 'keywords', 'parts', 'ports', 'label', 'text'],
    properties: {
      name: { type: 'string' },
      keywords: { type: 'array', items: { type: 'string' } },
      parts: {
        type: 'array',
        items: {
          type: 'object',
          additionalProperties: false,
          required: ['d', 'paint'],
          properties: {
            d: { type: 'string' },
            paint: { type: 'string', enum: ['body', 'line', 'solid'] },
          },
        },
      },
      ports: {
        type: 'array',
        items: {
          type: 'object',
          additionalProperties: false,
          required: ['x', 'y', 'side'],
          properties: {
            x: { type: 'number' },
            y: { type: 'number' },
            side: { type: 'string', enum: ['n', 'e', 's', 'w'] },
          },
        },
      },
      label: { type: 'string', enum: ['below', 'inside', 'none'] },
      text: {
        type: 'object',
        additionalProperties: false,
        required: ['x', 'y', 'width', 'height'],
        properties: {
          x: { type: 'number' },
          y: { type: 'number' },
          width: { type: 'number' },
          height: { type: 'number' },
        },
      },
    },
  },
}

const LEGACY_CREATE_SCHEMA: Record<string, unknown> = (() => {
  const full = OUTPUT_SCHEMA.create as { properties: Record<string, unknown>; required: string[] }
  const { drawing: _drawing, ...properties } = full.properties
  return { ...full, required: full.required.filter((r) => r !== 'drawing'), properties }
})()

export function promptFor(
  kind: Kind,
  draws: boolean,
): { system: string; schema: Record<string, unknown> | null; effort: Effort } {
  if (kind === 'create' && !draws) return { system: LEGACY_CREATE_SYSTEM, schema: LEGACY_CREATE_SCHEMA, effort: 'low' }
  return { system: SYSTEM[kind], schema: OUTPUT_SCHEMA[kind], effort: kind === 'create' || kind === 'shape' ? 'medium' : 'low' }
}

const REASON_STATUS: Record<string, number> = {
  bad_kind: 400,
  needs_plus: 402,
  limit_reached: 402,
  slow_down: 429,
  busy: 503,
  paused: 503,
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  })
}

export function continuation(prompt: string, answer: string): string {
  const plain = answer
    .replace(/<\/?text>/g, '')
    .replace(/^```.*$/gm, '')
    .replace(/^[ \t]*#{1,6}[ \t]+/gm, '')
    .replace(/^([ \t]*)[-*+][ \t]+\[[ xX]\][ \t]+/gm, '$1- ')
    .replace(/\*\*(\S(?:[^\n]*?\S)?)\*\*/g, '$1')
    .replace(/__(\S(?:[^\n]*?\S)?)__/g, '$1')
    .trim()
  const own = prompt.trim()
  if (!plain.startsWith(own)) return plain
  const rest = plain.slice(own.length)
  return /^[\p{L}\p{N}]/u.test(rest) ? plain : rest.trim()
}

export async function handleAi(request: Request, deps: AiDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method_not_allowed' })

  const auth = request.headers.get('authorization') ?? ''
  const bearer = /^Bearer ([A-Za-z0-9._-]{20,4096})$/.exec(auth)?.[1]
  if (!bearer) return json(401, { error: 'not_signed_in' })

  const declared = Number(request.headers.get('content-length') ?? '0')
  if (declared > MAX_BODY_BYTES) return json(413, { error: 'too_large' })
  const raw = await readLimited(request, MAX_BODY_BYTES)
  if (raw === null) return json(413, { error: 'too_large' })

  let body: unknown
  try {
    body = JSON.parse(raw)
  } catch {
    return json(400, { error: 'bad_request' })
  }
  if (typeof body !== 'object' || body === null) return json(400, { error: 'bad_request' })
  const { kind, prompt, draws } = body as Record<string, unknown>
  if (typeof kind !== 'string' || !(KINDS as readonly string[]).includes(kind)) return json(400, { error: 'bad_kind' })
  if (typeof prompt !== 'string' || prompt.trim().length === 0) return json(400, { error: 'bad_request' })
  if (prompt.length > MAX_INPUT_CHARS) return json(413, { error: 'too_large' })

  if (!deps.model) return json(503, { error: 'unavailable' })

  const taken = await deps.rpc('ai_take', { kind }, bearer)
  if (taken.status === 401 || taken.status === 403) return json(401, { error: 'not_signed_in' })
  if (taken.status !== 200) return json(503, { error: 'unavailable' })
  const answer = taken.json as TakeAnswer
  if (!answer || answer.ok !== true) {
    const reason = answer && answer.ok === false ? answer.reason : 'unavailable'
    return json(REASON_STATUS[reason] ?? 503, { error: reason })
  }
  if (prompt.length > answer.max_input_chars) return json(413, { error: 'too_large' })

  const { system, schema, effort } = promptFor(kind as Kind, draws === true)
  let result
  try {
    result = await deps.model({
      system,
      prompt: kind === 'complete' ? `<text>${prompt}</text>` : prompt,
      maxTokens: Math.min(MAX_OUTPUT_TOKENS, answer.max_output_tokens),
      effort,
      schema,
    })
  } catch {
    return json(503, { error: 'unavailable' })
  }

  await deps
    .rpc('ai_report', { call_id: answer.id, input_tokens: result.inputTokens, output_tokens: result.outputTokens }, bearer)
    .catch(() => undefined)

  if (result.refused) return json(422, { error: 'declined', remaining: answer.remaining })
  if (OUTPUT_SCHEMA[kind as Kind]) {
    try {
      return json(200, { data: JSON.parse(result.text), remaining: answer.remaining })
    } catch {
      return json(502, { error: 'incomplete', remaining: answer.remaining })
    }
  }
  const text = kind === 'complete' ? continuation(prompt, result.text) : result.text
  return json(200, { text, remaining: answer.remaining })
}

async function readLimited(request: Request, limit: number): Promise<string | null> {
  if (!request.body) return ''
  const reader = request.body.getReader()
  const chunks: Uint8Array[] = []
  let size = 0
  for (;;) {
    const { done, value } = await reader.read()
    if (done) break
    size += value.byteLength
    if (size > limit) {
      await reader.cancel().catch(() => undefined)
      return null
    }
    chunks.push(value)
  }
  return new TextDecoder().decode(Buffer.concat(chunks))
}
