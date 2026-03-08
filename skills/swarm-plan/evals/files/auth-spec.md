# User Authentication

## Goal
Add JWT-based user authentication to our existing Express.js REST API.

## Requirements
- Sign-up endpoint: POST /api/auth/register (email, password)
- Login endpoint: POST /api/auth/login returns JWT
- Auth middleware that protects existing /api/projects and /api/tasks routes
- Passwords hashed with bcrypt, tokens expire in 24h
- User model stored in existing PostgreSQL database via Prisma

## Out of Scope
- OAuth / social login
- Email verification
- Password reset flow

## Existing Stack
- Express.js 4, TypeScript, Prisma ORM, PostgreSQL
- Tests use Jest + Supertest
- Project root: src/, tests/, prisma/
