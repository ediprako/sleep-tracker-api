# Sleep Tracker API

A Rails 8 API that tracks users' sleep sessions (clock in / clock out), with cursor-based pagination and Swagger documentation.

- [About](#about)
- [Tech Stack](#tech-stack)
- [Quick Start](#quick-start)
- [API Documentation](#api-documentation)
- [Testing](#testing)

## About

Sleep Tracker API allows users to record sleep sessions with `clock_in` and `clock_out` endpoints.

### Features

- Clock In / Clock Out Session
- Follow / Unfollow Other User
- View User Sleep Reports
- View Following Sleep Reports

## Tech Stack

- Ruby 3.2.3
- Rails 8.0.3
- PostgreSQL 15
- Docker & Docker Compose (for development)

## Quick Start

### Using Docker

```bash
docker-compose up --build
```

### Using Rails

```bash
bundle install
rails db:create db:migrate
rails s
```

## API Documentation

### Authentication

All endpoints require authentication via the X-User-ID header with the user id.

### Endpoint

- `POST /api/v1/sleep_records/clock_in`
- `PATCH /api/v1/sleep_records/clock_out`
- `GET /api/v1/sleep_records`
- `POST /api/v1/follows/follow`
- `DELETE /api/v1/follows/unfollow/:user_id`
- `GET /api/v1/friends/sleep_records`

Example request:

```bash
curl -X POST http://localhost:3000/api/v1/sleep_records/clock_in \
  -H "Content-Type: application/json" \
  -H "X-User-ID: 0192d6a6-b2c6-7ca1-8653-8d246e6eaa99"
```

### Swagger UI

👉 [http://localhost:3000/api-docs](http://localhost:3000/api-docs)

### Testing

```bash
bundle exec rspec
```
