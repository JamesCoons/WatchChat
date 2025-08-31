# WatchChat Relay (Vercel)

This is a minimal relay endpoint for the WatchChat app.

What it provides (dev stub)
- POST /api/realtime/session → returns a short-lived session descriptor:
  {
    "wssURL", "clientToken", "model", "inputSampleRate", "outputSampleRate", "encoding", "useBinaryAudioFrames", "expiresIn"
  }
- It currently returns stubbed values so you can wire the watch app. Replace with real logic later.

Deploy (CLI)
1) Install the Vercel CLI if needed:
   npm i -g vercel

2) From this folder, run:
   vercel
   - Follow prompts to log in and link the project

3) For a production URL:
   vercel --prod

Deploy (Dashboard)
- Push this folder to a Git repo and import it in Vercel.

After deploy
- You’ll get a URL like:
  https://<your-project>.vercel.app
- Set this in the watch app at:
  Watch/Extension/Configuration.swift → RELAY_URL = https://<your-project>.vercel.app/api/realtime/session

Next steps (when ready)
- Set OPENAI_API_KEY in your Vercel project (Project → Settings → Environment Variables). Redeploy.
- The endpoint will mint a short‑lived client token by calling OpenAI’s /v1/realtime/sessions and return:
  { wssURL, clientToken, model, inputSampleRate, outputSampleRate, encoding, useBinaryAudioFrames, expiresIn }
- Never expose your OpenAI API key to the client. Keep it as a Vercel environment variable and use it only server-side.

