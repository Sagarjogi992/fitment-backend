# Fitment Backend (Express + TypeScript + Knex + MySQL)

## Setup
1) Install deps: `npm i`
2) Copy `.env.example` to `.env` and fill values.
3) Create DB and run schema: `mysql -uUSER -pPASSWORD DATABASE < schema.sql`
4) Start dev: `npm run dev` (default port 8080)

## Routes
- `POST /auth/register` `{ email, password, role? }`
- `POST /auth/login` -> `{ token }`
- CRUD for: /brands, /models, /variants, /master-parts, /services, /service-master-parts, /problems, /problem-service-links, /skus, /fitment-groups, /group-criteria
- Search fitment: `POST /fitment/search` `{ brand, model, year, features[], fuel_stages[] }`
- Diagnostics: `POST /diagnostics/recommendations` `{ problem_id }`

Use `Authorization: Bearer <token>` for all non-auth endpoints.
