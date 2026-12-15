// One adapter per API family. Conversations are stored in Anthropic-style blocks
// (text / tool_use / tool_result) and converted to each provider's format on send.
export const PROVIDERS = {
  anthropic: { name: 'Claude (Anthropic)', base: 'https://api.anthropic.com/v1', model: 'claude-sonnet-5-5', keyUrl: 'https://console.anthropic.com/settings/keys' },
  openai: { name: 'ChatGPT (OpenAI)', base: 'https://api.openai.com/v1', model: 'gpt-5', keyUrl: 'https://platform.openai.com/api-keys' },
  google: { name: 'Gemini (Google)', base: 'https://generativelanguage.googleapis.com/v1beta', model: 'gemini-2.5-pro', keyUrl: 'https://aistudio.google.com/apikey' },
  openrouter: { name: 'OpenRouter', base: 'https://openrouter.ai/api/v1', model: '', keyUrl: 'https://openrouter.ai/keys' },
  custom: { name: 'Other AI service', base: '', model: '', keyUrl: '' },
  ollama: { name: 'Ollama (local)', base: 'http://127.0.0.1:11434/v1', model: '', keyUrl: '' },
};

const headers = (id, key) =>
  id === 'anthropic' ? { 'content-type': 'application/json', 'x-api-key': key, 'anthropic-version': '2023-06-01', 'anthropic-dangerous-direct-browser-access': 'true' }
  : id === 'google' ? { 'content-type': 'application/json', 'x-goog-api-key': key }
  : { 'content-type': 'application/json', ...(key && { authorization: `Bearer ${key}` }) };

async function call(url, id, key, body) {
  const r = await fetch('/proxy', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ url, method: body ? 'POST' : 'GET', headers: headers(id, key), body: body && JSON.stringify(body) }) });
  const d = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(d.error?.message || (typeof d.error === 'string' ? d.error : '') || `${r.status} ${r.statusText}`);
  return d;
}
const baseOf = (id, p) => (p.base || PROVIDERS[id].base).replace(/\/$/, '');

export async function listModels(id, p) {
  const b = baseOf(id, p);
  if (id === 'google') {
    const d = await call(`${b}/models?pageSize=200`, id, p.key);
    return d.models.filter((m) => m.supportedGenerationMethods?.includes('generateContent')).map((m) => m.name.replace('models/', ''));
  }
  const d = await call(`${b}/models${id === 'anthropic' ? '?limit=100' : ''}`, id, p.key);
  let ids = d.data.map((m) => m.id);
  if (id === 'openai') ids = ids.filter((m) => /^(gpt|o\d|chatgpt)/.test(m) && !/audio|realtime|tts|transcribe|image|search/.test(m));
  return id === 'anthropic' ? ids : ids.sort();
}

const plainBlock = ({ type, text, id, name, input, tool_use_id, content }) => ({ type, text, id, name, input, tool_use_id, content });

function toOpenAI(system, msgs) {
  const out = system ? [{ role: 'system', content: system }] : [];
  for (const m of msgs) {
    if (typeof m.content === 'string') { out.push({ role: m.role, content: m.content }); continue; }
    if (m.role === 'assistant') {
      const calls = m.content.filter((b) => b.type === 'tool_use').map((b) => ({ id: b.id, type: 'function', function: { name: b.name, arguments: JSON.stringify(b.input) } }));
      out.push({ role: 'assistant', content: m.content.filter((b) => b.type === 'text').map((b) => b.text).join('') || null, ...(calls.length && { tool_calls: calls }) });
    } else {
      const imgs = [];
      for (const b of m.content) {
        if (b.type !== 'tool_result') { out.push({ role: 'user', content: b.text }); continue; }
        const arr = Array.isArray(b.content) ? b.content : [{ type: 'text', text: b.content }];
        out.push({ role: 'tool', tool_call_id: b.tool_use_id, content: arr.filter((x) => x.type === 'text').map((x) => x.text).join('\n') || 'OK' });
        arr.filter((x) => x.type === 'image').forEach((x) => imgs.push({ type: 'image_url', image_url: { url: `data:${x.source.media_type};base64,${x.source.data}` } }));
      }
      if (imgs.length) out.push({ role: 'user', content: [{ type: 'text', text: 'Screenshot:' }, ...imgs] });
    }
  }
  return out;
}

function toGemini(msgs) {
  const names = {};
  for (const m of msgs) if (Array.isArray(m.content)) for (const b of m.content) if (b.type === 'tool_use') names[b.id] = b.name;
  return msgs.map((m) => ({
    role: m.role === 'assistant' ? 'model' : 'user',
    parts: typeof m.content === 'string' ? [{ text: m.content }] : m.content.flatMap((b) =>
      b.type === 'text' ? { text: b.text }
      : b.type === 'tool_use' ? b._part || { functionCall: { name: b.name, args: b.input } } // _part keeps Gemini's thought signature
      : [{ functionResponse: { name: names[b.tool_use_id], response: { result: typeof b.content === 'string' ? b.content : b.content.filter((x) => x.type === 'text').map((x) => x.text).join('\n') } } }, ...(Array.isArray(b.content) ? b.content.filter((x) => x.type === 'image').map((x) => ({ inlineData: { mimeType: x.source.media_type, data: x.source.data } })) : [])]),
  }));
}

// Returns an array of blocks: { type: 'text' } and/or { type: 'tool_use' }.
export async function chat(id, p, model, system, msgs, tools, { temp, max }) {
  const b = baseOf(id, p);
  if (id === 'anthropic') {
    const d = await call(`${b}/messages`, id, p.key, {
      model, max_tokens: max, system: system || undefined, ...(tools.length && { tools }), ...(temp !== '' && { temperature: +temp }),
      messages: msgs.map((m) => ({ role: m.role, content: typeof m.content === 'string' ? m.content : m.content.map(plainBlock) })),
    });
    return d.content.filter((x) => x.type === 'text' || x.type === 'tool_use');
  }
  if (id === 'google') {
    const d = await call(`${b}/models/${model}:generateContent`, id, p.key, {
      contents: toGemini(msgs),
      ...(system && { systemInstruction: { parts: [{ text: system }] } }),
      ...(tools.length && { tools: [{ functionDeclarations: tools.map((t) => ({ name: t.name, description: t.description, parameters: Object.keys(t.input_schema.properties).length ? t.input_schema : undefined })) }] }),
      generationConfig: { maxOutputTokens: max, ...(temp !== '' && { temperature: +temp }) },
    });
    const parts = d.candidates?.[0]?.content?.parts;
    if (!parts) throw new Error(d.promptFeedback?.blockReason ? `Blocked: ${d.promptFeedback.blockReason}` : 'Empty response from Gemini');
    return parts.filter((x) => !x.thought && (x.text || x.functionCall)).map((x) =>
      x.functionCall ? { type: 'tool_use', id: crypto.randomUUID(), name: x.functionCall.name, input: x.functionCall.args || {}, _part: x } : { type: 'text', text: x.text });
  }
  // OpenAI and anything OpenAI-compatible (OpenRouter, Groq, Mistral, xAI, DeepSeek, Ollama, LM Studio...)
  const d = await call(`${b}/chat/completions`, id, p.key, {
    model, messages: toOpenAI(system, msgs), [id === 'openai' ? 'max_completion_tokens' : 'max_tokens']: max,
    ...(temp !== '' && { temperature: +temp }),
    ...(tools.length && { tools: tools.map((t) => ({ type: 'function', function: { name: t.name, description: t.description, parameters: t.input_schema } })) }),
  });
  const m = d.choices[0].message;
  return [
    ...(m.content ? [{ type: 'text', text: m.content }] : []),
    ...(m.tool_calls || []).map((c) => ({ type: 'tool_use', id: c.id, name: c.function.name, input: JSON.parse(c.function.arguments || '{}') })),
  ];
}
