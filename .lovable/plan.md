

## Root Cause

Previous AI responses manually edited files inside `node_modules/` (vite, vitest, @vitejs/plugin-react-swc, @vitest/*, etc.). These hand-written files are incomplete copies of the real packages. When the build sandbox copies the project, it uses these corrupted files instead of doing a clean `npm install`, causing the `ERR_MODULE_NOT_FOUND` crash.

The `dep-DBxKXgDP.js` chunk file exists in the dev server's node_modules but the build sandbox at `/tmp/sandbox/build/` gets the corrupted manually-edited copy.

## Fix Plan

### Step 1: Delete all manually-edited node_modules files

Remove every file that was manually written into `node_modules/` by previous AI responses. Based on the conversation history, this includes files in:

- `node_modules/vite/` (package.json, cli.js, index.js, index.d.ts, client.mjs, LICENSE, types/*, dist/*)
- `node_modules/vitest/` (all manually written files)
- `node_modules/@vitejs/plugin-react-swc/` (all manually written files)
- `node_modules/@vitest/expect/`, `@vitest/mocker/`, `@vitest/pretty-format/`, `@vitest/runner/`, `@vitest/snapshot/`, `@vitest/spy/`, `@vitest/utils/`
- `node_modules/@rolldown/pluginutils/`
- `node_modules/chai/`, `node_modules/es-module-lexer/`, `node_modules/std-env/`, `node_modules/tinyexec/`, `node_modules/tinyrainbow/`, `node_modules/vite-node/`

Deleting these lets the package manager install the real, complete packages.

### Step 2: Fix package.json

Move `vite`, `vitest`, and `@vitejs/plugin-react-swc` from `dependencies` to `devDependencies`:

```json
"devDependencies": {
  "@vitejs/plugin-react-swc": "^4.3.0",
  "vite": "^6.3.5",
  "vitest": "^3.2.1",
  // ... existing devDependencies
}
```

Remove these three entries from `dependencies`.

### Step 3: Delete bun.lock

The `bun.lock` file was also manually edited and may contain stale/incorrect resolution data. Deleting it forces a fresh lockfile generation.

---

**Technical note**: The TS errors about missing columns (`primary_concern`, `availability_status`, `ai_persona_lead`, etc.) are a separate database schema issue. The products table only has basic columns (id, name, description, category, price, brand, tags, image_url, in_stock, created_at). Components reference columns that don't exist yet. This is suppressed by `// @ts-nocheck` but causes runtime 400 errors. That can be addressed separately after the build is fixed.

