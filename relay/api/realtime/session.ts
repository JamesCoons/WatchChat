export const runtime = 'edge'

interface RelayRequestBody {
  deviceId?: string
  platform?: string
  app?: string
  preferredModel?: string
}

export async function POST(request: Request) {
  try {
    const apiKey = process.env.OPENAI_API_KEY
    if (!apiKey) {
      return json({ error: { code: 'config_missing', message: 'OPENAI_API_KEY is not set' } }, 500)
    }

    const body = (await request.json().catch(() => ({}))) as RelayRequestBody
    const model = body.preferredModel || 'gpt-realtime-preview'

    // Configure audio formats for the realtime session
    const inputSampleRate = 16000
    const outputSampleRate = 16000
    const encoding = 'pcm16'

    // Create a short‑lived client token with the provider (server-side secret)
    const upstream = await fetch('https://api.openai.com/v1/realtime/sessions', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${apiKey}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        // Keep the session creation minimal; configure audio after connecting via session.update
        model
      })
    })

    const text = await upstream.text()
    if (!upstream.ok) {
      return json({ error: { code: 'upstream_error', message: text } }, upstream.status)
    }

    let parsed: any
    try { parsed = JSON.parse(text) } catch {
      return json({ error: { code: 'upstream_parse_error', message: text } }, 502)
    }

    // Expected shape (example):
    // { client_secret: { value: 'ephemeral-key', expires_at: 1730000000 }, ... }
    const clientSecret = parsed?.client_secret?.value
    const expiresAt = parsed?.client_secret?.expires_at // epoch seconds, if present
    const nowSec = Math.floor(Date.now() / 1000)
    const expiresIn = typeof expiresAt === 'number' ? Math.max(0, expiresAt - nowSec) : 60

    if (!clientSecret) {
      return json({ error: { code: 'upstream_missing_token', message: 'No client_secret.value in upstream response' } }, 502)
    }

    return json({
      wssURL: `wss://api.openai.com/v1/realtime?model=${encodeURIComponent(model)}`,
      clientToken: clientSecret,
      model,
      inputSampleRate,
      outputSampleRate,
      encoding,
      useBinaryAudioFrames: true,
      expiresIn
    })
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : 'unknown error'
    return json({ error: { code: 'internal_error', message } }, 500)
  }
}

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json' }
  })
}

