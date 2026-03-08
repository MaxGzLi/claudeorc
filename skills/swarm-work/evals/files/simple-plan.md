# Implementation Plan: Add Utility Modules

## Goal

Add three independent utility modules to the shared library: a string formatter, a date parser, and a slug generator.

## Architecture

Node.js project using TypeScript. Utilities live in `src/utils/`, tests in `src/utils/__tests__/`.

## Tech Stack

- TypeScript 5.x
- Vitest for testing
- Node.js 20

---

## Task 1: String Formatter Utility

**Files:** `src/utils/string-formatter.ts`, `src/utils/__tests__/string-formatter.test.ts`
**Depends on:** none
**Acceptance Criteria:**
- [ ] `capitalize(str)` capitalizes first letter of each word
- [ ] `truncate(str, maxLen)` truncates with ellipsis
- [ ] All edge cases tested (empty string, single char, already capitalized)

**Steps:**
1. Create `src/utils/string-formatter.ts` with `capitalize` and `truncate` exports
2. Write tests covering normal and edge cases
3. Verify tests pass

---

## Task 2: Date Parser Utility

**Files:** `src/utils/date-parser.ts`, `src/utils/__tests__/date-parser.test.ts`
**Depends on:** none
**Acceptance Criteria:**
- [ ] `parseRelative(str)` handles "3 days ago", "in 2 hours", "yesterday"
- [ ] Returns `Date` objects
- [ ] Throws on unparseable input

**Steps:**
1. Create `src/utils/date-parser.ts` with `parseRelative` export
2. Write tests for each supported format and error cases
3. Verify tests pass

---

## Task 3: Slug Generator Utility

**Files:** `src/utils/slug.ts`, `src/utils/__tests__/slug.test.ts`
**Depends on:** none
**Acceptance Criteria:**
- [ ] `slugify(str)` converts to lowercase kebab-case
- [ ] Strips special characters and collapses whitespace
- [ ] Handles unicode by transliterating common accented chars

**Steps:**
1. Create `src/utils/slug.ts` with `slugify` export
2. Write tests including unicode input and special characters
3. Verify tests pass
