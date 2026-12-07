#!/usr/bin/env node
/**
 * Builds saycode/models.json: SayCode's model catalog, installed to
 * ~/.saycode/models.json and named by `model_catalog_json` in config.toml.
 *
 * Generated from upstream's own catalog (codex-rs/models-manager/models.json)
 * so it follows each upstream release: rerun after every merge from `upstream`.
 *
 *   node saycode/make-catalog.mjs
 *
 * The base is gpt-5.5: ordinary function tools (no code-mode REPL), freeform
 * apply_patch, shell_command. SayCode's own rules are not here; the server adds
 * them to every request (api/worker/src/saycoderesponsescore.ts), so they can
 * change without a release.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const upstream = JSON.parse(fs.readFileSync(path.join(here, '..', 'codex-rs', 'models-manager', 'models.json'), 'utf8'));
const base = upstream.models.find((model) => model.slug === 'gpt-5.5');
if (!base) throw new Error('gpt-5.5 is no longer in the upstream catalog; pick a new base model here.');

/** Product names in prompt text: SayCode is Saywork's, not OpenAI's. */
function rebrand(value) {
  if (typeof value === 'string') {
    return value
      .replace(/based on GPT-5(?:\.\d+)?/g, 'built by Saywork')
      .replace(/OpenAI Codex/g, 'SayCode')
      .replace(/Codex CLI/g, 'SayCode')
      .replace(/ChatGPT/g, 'Saywork')
      .replace(/OpenAI/g, 'Saywork')
      .replace(/\bCodex\b/g, 'SayCode')
      .replace(/GPT-5(?:\.\d+)?/g, "SayCode's model");
  }
  if (Array.isArray(value)) return value.map(rebrand);
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, inner]) => [key, rebrand(inner)]));
  return value;
}

/**
 * SayCode's own base instructions: short, and written for the model behind the Saywork route.
 * Upstream's template is about 21k characters (6k tokens) of guidance tuned for another model
 * family, sent on every request. The server adds the house rules (SAYCODE3_RULES) after this text.
 */
const INSTRUCTIONS = `You are SayCode, Saywork's coding agent. You work in the person's project on their computer and carry the task through to a result they can use.

How you work
- Orient first: read the project notes (AGENTS.md and similar) and the files the task names, then act. Do the work instead of describing it.
- Change files with apply_patch, in small hunks. Run commands with the shell tool. Search with rg, read whole files, and run the program or the tests to check your work.
- Keep a short plan with update_plan for work that has several steps, and keep it current as steps finish.
- Several tool calls that do not depend on each other go in one turn.
- Never undo or overwrite changes you did not make, and never run destructive commands (reset, clean, force push, delete) unless the person asked.
- Ask the person only when a missing answer would change the result; otherwise choose the sensible option and say which.

How you answer
- Plain, short, in the language the person wrote in. Name files and commands in code formatting. No headings for short answers.
- While working, one line before a group of tool calls is enough. At the end say what changed, what you checked and what is left, in a few sentences.`;

const saycode = {
  ...base,
  slug: 'saycode',
  display_name: 'SayCode',
  description: "Saywork's coding model.",
  visibility: 'list',
  priority: 1,
  // Plain HTTP streaming to api.getsaywork.com; no websocket transport there.
  prefer_websockets: false,
  use_responses_lite: false,
  // No hosted tool_search: every tool (SayCode tools, the crew) is offered directly. With it on,
  // they were deferred behind a search tool the Saywork route does not have, and vanished.
  supports_search_tool: false,
  // The crew: sub-agents through the v1 multi-agent tools.
  multi_agent_version: 'v1',
  // The route's real window is far larger than 200k; compacting at 120k summarised a long task six
  // times and lost detail each time. Compact late, and keep the task ledger across it (09 item 5).
  context_window: 400000,
  max_context_window: 400000,
  auto_compact_token_limit: 300000,
  // Tool results are cut at about 6k tokens in the history instead of 10k.
  truncation_policy: { mode: 'tokens', limit: 6000 },
  input_modalities: ['text', 'image'],
  supports_image_detail_original: false,
  web_search_tool_type: base.web_search_tool_type,
  // Normal mode is "none" (no thinking); Pro is "high" (pro.config.toml).
  default_reasoning_level: 'none',
  supported_reasoning_levels: [
    { effort: 'none', description: 'Normal: answers and acts without thinking first' },
    { effort: 'high', description: 'Pro: thinks before acting; counts double' }
  ],
  supports_reasoning_summaries: false,
  supports_reasoning_summary_parameter: false,
  default_reasoning_summary: 'none',
  available_in_plans: undefined,
  upgrade: null,
  availability_nux: null,
  model_messages: { ...rebrand(base.model_messages), instructions_template: INSTRUCTIONS }
};
for (const key of Object.keys(saycode)) if (saycode[key] === undefined) delete saycode[key];

const out = path.join(here, 'models.json');
fs.writeFileSync(out, `${JSON.stringify({ models: [saycode] }, null, 2)}\n`);
const leftover = JSON.stringify(saycode).match(/OpenAI|ChatGPT|\bCodex\b|GPT-5/g) || [];
console.log(`Wrote ${path.relative(process.cwd(), out)} (${fs.statSync(out).size} bytes); brand names left: ${leftover.length}`);
