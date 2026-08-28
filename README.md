# WanderMate — Launch-Ready Production Blueprint

This package upgrades the prototype into a production-oriented monorepo blueprint.

## Recommended production stack
- Next.js/React frontend
- Node.js API
- PostgreSQL
- S3-compatible object storage for profile/trip photos
- Redis for rate limiting, sessions and realtime fan-out
- Managed email provider for verification/password reset
- Managed deployment (Vercel/Render/Fly/AWS/etc.)
- Error monitoring + analytics

## Included in this package
- Production database schema
- API contract and validation rules
- Security checklist
- Deployment environment template
- Privacy/safety product requirements
- Frontend launch shell

## Important
Do not use development secrets in production. Generate a strong JWT/session secret, use managed PostgreSQL, HTTPS, secure cookies, backups, and a secrets manager.
