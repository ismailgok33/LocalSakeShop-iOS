#!/usr/bin/env node
// Minimal, dependency-free MCP stdio server exposing one tool: validate_shop_payload.
// Speaks newline-delimited JSON-RPC 2.0 over stdin/stdout. The validation logic lives in
// validate.mjs and is unit-tested separately (test.mjs).
import { createInterface } from 'node:readline'
import { validateShopPayload } from './validate.mjs'

const TOOL = {
  name: 'validate_shop_payload',
  description:
    'Validate a sake-shop JSON payload against the data contract. Returns structured errors ' +
    '(field + issue) and a normalized form. Never returns ambiguous output.',
  inputSchema: {
    type: 'object',
    required: ['payload'],
    additionalProperties: false,
    properties: {
      payload: {
        description: 'The shops payload — a JSON array (or a JSON string of one).',
        oneOf: [{ type: 'array' }, { type: 'string' }],
      },
    },
  },
}

const SERVER_INFO = { name: 'sake-validator', version: '1.0.0' }
const PROTOCOL_VERSION = '2024-11-05'

function send(msg) {
  process.stdout.write(JSON.stringify(msg) + '\n')
}

function handle(req) {
  const { id, method, params } = req
  switch (method) {
    case 'initialize':
      return {
        jsonrpc: '2.0',
        id,
        result: { protocolVersion: PROTOCOL_VERSION, capabilities: { tools: {} }, serverInfo: SERVER_INFO },
      }
    case 'tools/list':
      return { jsonrpc: '2.0', id, result: { tools: [TOOL] } }
    case 'tools/call': {
      if (params?.name !== TOOL.name) {
        return { jsonrpc: '2.0', id, error: { code: -32602, message: `unknown tool: ${params?.name}` } }
      }
      const result = validateShopPayload(params?.arguments?.payload)
      return {
        jsonrpc: '2.0',
        id,
        result: { content: [{ type: 'text', text: JSON.stringify(result, null, 2) }], isError: !result.valid },
      }
    }
    default:
      return null // notifications (no id) and unknown methods get no response
  }
}

const rl = createInterface({ input: process.stdin })
rl.on('line', (line) => {
  const trimmed = line.trim()
  if (!trimmed) return
  let req
  try {
    req = JSON.parse(trimmed)
  } catch {
    return send({ jsonrpc: '2.0', id: null, error: { code: -32700, message: 'parse error' } })
  }
  const res = handle(req)
  if (res && req.id !== undefined) send(res)
})
