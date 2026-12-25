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

Setup instructions will be added as each part is built.

## License

[MIT](LICENSE)
