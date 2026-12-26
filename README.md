# FixIt

A booking app for maintenance, technical support and home services, designed for Syria, in Arabic and English.

> **Status:** early development (milestone M0: project setup). The features below are planned, not yet built.

## Planned features

- One Flutter app with three roles: Customer, Technician and Admin
- Booking lifecycle with first-to-accept dispatch and Admin reassignment
- Arabic (RTL) and English (LTR)
- Offline reading of your own bookings
- Cash payments, ratings, disputes and reports

## Stack

| Part | Technology |
|---|---|
| App | Flutter, Provider, go_router, Dio |
| API | Django REST Framework, JWT |
| Database | PostgreSQL |

## Repository

```
mobile/    Flutter app
backend/   Django API
docs/      Requirements, architecture and design
```

## Documentation

1. [Requirements](docs/00-requirements.md)
2. [System overview](docs/01-system-overview.md)
3. [Data model](docs/02-data-model.md)
4. [API contract](docs/03-api-contract.md)
5. [Flutter architecture](docs/04-flutter-architecture.md)
6. [Security and deployment](docs/05-security-deployment.md)
7. [UI/UX design](docs/06-ui-ux-design.md)

## Backend setup (Windows)

Needs Python 3.14 and PostgreSQL. Run in PowerShell.

1. Create the database (change the PostgreSQL version in the path if needed):

   ```powershell
   & "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -h 127.0.0.1
   ```

   ```sql
   CREATE ROLE fixit LOGIN CREATEDB;
   \password fixit
   CREATE DATABASE fixit OWNER fixit ENCODING 'UTF8' TEMPLATE template0;
   \q
   ```

2. Install and configure:

   ```powershell
   cd backend
   py -3.14 -m venv .venv
   .\.venv\Scripts\Activate.ps1
   python -m pip install -r requirements.txt
   Copy-Item .env.example .env
   ```

   In `.env`, set `DB_PASSWORD`, and set `DJANGO_SECRET_KEY` to the output of:

   ```powershell
   python -c "import secrets; print(secrets.token_urlsafe(50))"
   ```

3. Run:

   ```powershell
   python manage.py migrate
   python manage.py test
   python manage.py runserver
   ```

To create an Admin account: `python manage.py createsuperuser`

## License

[MIT](LICENSE)
