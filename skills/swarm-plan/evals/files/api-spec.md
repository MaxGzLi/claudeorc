# Order Processing System

## Goal
Build a REST API with database persistence and background job processing for an e-commerce order pipeline.

## Components
1. **REST API** (FastAPI): CRUD for products, orders, customers
2. **Database** (PostgreSQL + SQLAlchemy): products, orders, order_items, customers tables
3. **Background Jobs** (Celery + Redis): order confirmation emails, inventory updates, nightly sales reports

## Requirements
- Orders transition through states: pending -> confirmed -> shipped -> delivered
- Creating an order triggers async confirmation email via Celery
- Inventory decremented on order confirmation (atomic, handles race conditions)
- Nightly Celery beat task generates sales report CSV
- All endpoints require API key auth header

## Technical Stack
- Python 3.12, FastAPI, SQLAlchemy 2.0, Alembic migrations
- Celery 5 with Redis broker
- pytest + httpx for testing
- Docker Compose for local dev
