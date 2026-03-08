# Implementation Plan: Config and Env Loader

## Goal

Add a config module that loads from multiple sources with precedence, and an env validator that checks required variables at startup.

## Architecture

Node.js CLI tool. Config lives in `src/config/`, tests in `src/config/__tests__/`. The project already has a `config.schema.json` that defines allowed keys and types — the config loader must validate against it.

## Tech Stack

- TypeScript 5.x
- Vitest for testing
- Node.js 20

---

## Task 1: Config Loader

**Files:** `src/config/loader.ts`, `src/config/__tests__/loader.test.ts`
**Depends on:** none
**Acceptance Criteria:**
- [ ] Loads from (in precedence order): env vars > `.env.local` > `.env` > defaults
- [ ] Validates loaded config against `config.schema.json`
- [ ] Throws descriptive error on type mismatch (e.g. "PORT must be number, got string 'abc'")
- [ ] Supports nested keys via `__` separator in env vars (e.g. `DB__HOST` maps to `{ db: { host: ... } }`)
- [ ] Freezes returned config object (no accidental mutation)

**Steps:**
1. Create loader that reads each source in order
2. Implement merge logic with correct precedence
3. Add schema validation against `config.schema.json`
4. Add nested key expansion for `__` separator
5. Freeze the final object
6. Write tests covering precedence, validation errors, nesting, and freeze behavior

---

## Task 2: Env Validator

**Files:** `src/config/env-validator.ts`, `src/config/__tests__/env-validator.test.ts`
**Depends on:** none
**Acceptance Criteria:**
- [ ] `validate(required: string[])` checks all listed env vars exist and are non-empty
- [ ] Returns `{ valid: true }` or `{ valid: false, missing: [...] }`
- [ ] Optionally accepts type coercion rules (e.g. PORT should be numeric)
- [ ] Provides helpful error message listing all missing vars at once, not failing on first

**Steps:**
1. Create validator function that checks process.env
2. Implement batch checking (collect all missing, don't fail-fast)
3. Add type coercion validation
4. Write tests with mocked env vars
5. Verify tests pass
