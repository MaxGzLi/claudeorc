# Implementation Plan: User Auth Flow

## Goal

Add user authentication with JWT tokens: a token service, a user repository, an auth middleware, and a protected route handler.

## Architecture

Express.js REST API. Services in `src/services/`, middleware in `src/middleware/`, routes in `src/routes/`. Tests colocated in `__tests__/` subdirectories.

## Tech Stack

- TypeScript 5.x
- Express 4.x
- jsonwebtoken
- Vitest for testing

---

## Task 1: JWT Token Service

**Files:** `src/services/token-service.ts`, `src/services/__tests__/token-service.test.ts`
**Depends on:** none
**Acceptance Criteria:**
- [ ] `sign(payload)` returns a JWT string
- [ ] `verify(token)` returns decoded payload or throws
- [ ] Uses env var `JWT_SECRET` with fallback for tests
- [ ] Token expiry configurable, defaults to 1h

**Steps:**
1. Create token service with `sign` and `verify` methods
2. Write tests for valid tokens, expired tokens, and invalid tokens
3. Verify tests pass

---

## Task 2: User Repository

**Files:** `src/services/user-repo.ts`, `src/services/__tests__/user-repo.test.ts`
**Depends on:** none
**Acceptance Criteria:**
- [ ] `findByEmail(email)` returns user or null
- [ ] `verifyPassword(user, password)` compares hashed password
- [ ] Uses in-memory store with seed data for now
- [ ] Passwords stored as bcrypt hashes

**Steps:**
1. Create user repository with in-memory store and seed users
2. Implement `findByEmail` and `verifyPassword`
3. Write tests for found/not-found and correct/incorrect password
4. Verify tests pass

---

## Task 3: Auth Middleware

**Files:** `src/middleware/auth.ts`, `src/middleware/__tests__/auth.test.ts`
**Depends on:** Task 1
**Acceptance Criteria:**
- [ ] Extracts Bearer token from Authorization header
- [ ] Calls token service to verify
- [ ] Sets `req.user` on success, returns 401 on failure
- [ ] Passes through if token valid

**Steps:**
1. Create middleware that reads Authorization header
2. Use token service `verify` to validate
3. Write tests with mocked requests (valid token, missing token, bad token)
4. Verify tests pass

---

## Task 4: Login Route Handler

**Files:** `src/routes/auth-routes.ts`, `src/routes/__tests__/auth-routes.test.ts`
**Depends on:** Task 2
**Acceptance Criteria:**
- [ ] `POST /login` accepts `{ email, password }` body
- [ ] Returns `{ token }` on valid credentials
- [ ] Returns 401 with message on invalid credentials
- [ ] Uses user repo and token service

**Steps:**
1. Create route handler for POST /login
2. Look up user via repo, verify password, sign token
3. Write tests for successful login and failed login
4. Verify tests pass
