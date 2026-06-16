# MCP tooling catalog

MCP tools the pipeline (and any MCP client) can call. Each tool has a **typed input/output contract**
and returns **structured** output — never ambiguous text a caller must interpret.

## `validate_shop_payload`
Validates a sake-shop JSON payload against the data contract (`tech_specs/02-data-contract.md`).

- **Input** (`schema.json` → `input`): `{ payload: array | string }`.
- **Output** (`schema.json` → `output`): `{ valid: boolean, errors: [{ field, issue }], normalized: [...] | null }`.
  - `errors[].field` is a JSON path (e.g. `[3].coordinates`); `issue` is the constraint violated.
  - `normalized` synthesizes a stable `id` (the source has none), maps `coordinates: [lat,lng]` to
    `{ latitude, longitude }`, and preserves `picture: null`.
- **Errors:** never throws — malformed JSON / non-array / bad fields all come back as structured errors.

### Run / test
```bash
node mcp/validate-shop-payload/server.mjs   # stdio MCP server
node mcp/validate-shop-payload/test.mjs     # unit tests for the validator
```

### Register (committed at repo root in `.mcp.json`)
```json
{
  "mcpServers": {
    "sake-validator": { "command": "node", "args": ["mcp/validate-shop-payload/server.mjs"] }
  }
}
```
