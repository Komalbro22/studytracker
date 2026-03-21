import { serve } from "https://deno.land/std@0.168.0/http/server.ts"

const ONESIGNAL_APP_ID = Deno.env.get('ONESIGNAL_APP_ID') || '';
const ONESIGNAL_REST_API_KEY = Deno.env.get('ONESIGNAL_REST_API_KEY') || '';

serve(async (req) => {
  try {
    const { user_id, title, body, data } = await req.json()

    if (!user_id || !title || !body) {
      return new Response(
        JSON.stringify({ error: 'Missing required parameters: user_id, title, or body' }),
        { headers: { "Content-Type": "application/json" }, status: 400 }
      )
    }

    const payload = {
      app_id: ONESIGNAL_APP_ID,
      include_aliases: { "external_id": [user_id] },
      target_channel: "push",
      headings: { "en": title },
      contents: { "en": body },
      data: data || {}
    };

    const response = await fetch("https://onesignal.com/api/v1/notifications", {
      method: "POST",
      headers: {
        "Content-Type": "application/json; charset=utf-8",
        "Authorization": `Basic ${ONESIGNAL_REST_API_KEY}`
      },
      body: JSON.stringify(payload)
    });

    const result = await response.json();

    return new Response(
      JSON.stringify(result),
      { headers: { "Content-Type": "application/json" }, status: response.status }
    )
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { headers: { "Content-Type": "application/json" }, status: 500 }
    )
  }
})
