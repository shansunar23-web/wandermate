# Core API contract

POST /v1/auth/register
POST /v1/auth/login
POST /v1/auth/logout
POST /v1/auth/verify-email
POST /v1/auth/forgot-password
POST /v1/auth/reset-password

GET  /v1/me
PATCH /v1/me/profile

POST /v1/trips
GET  /v1/trips/mine
GET  /v1/trips/:id
PATCH /v1/trips/:id
DELETE /v1/trips/:id

GET /v1/discover?destination=&country=&state=&start=&end=&style=&interest=
GET /v1/travellers/:userId

POST /v1/connections
GET /v1/connections
PATCH /v1/connections/:id

GET /v1/conversations
GET /v1/conversations/:id/messages
POST /v1/conversations/:id/messages

POST /v1/users/:id/block
POST /v1/users/:id/report

GET /v1/notifications
PATCH /v1/notifications/:id/read

Matching score:
- Destination match: 40
- Date overlap: 30
- Travel style: 15
- Shared interests: up to 15
- Hard exclusions: blocked/suspended/private users
