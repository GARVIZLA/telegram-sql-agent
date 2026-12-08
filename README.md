# Conversational Telegram SQL Agent (n8n + Groq/Gemini + PostgreSQL)

AI-powered business data analytics agent that queries relational databases in **PostgreSQL (Neon)** using natural language directly from Telegram, delivering structured insights in under **2 seconds** with strict read-only guardrails.

## Workflow Architecture

```text
[Telegram Bot] --> [n8n Webhook Trigger] --> [AI Agent] --> [Telegram Response]
                                                 |
                       +-------------------------+-------------------------+
                       |                         |                         |
               [Primary LLM: Groq]       [Simple Memory]          [PostgreSQL Tool]
               [Fallback: Gemini]      (Context by chat.id)       (Neon Serverless)
```

## Tech Stack

- **Orchestration:** n8n (self-hosted via Docker / WSL2).
- **Large Language Models (LLMs):** Groq (primary low-latency inference) + Google Gemini (high-availability fallback model).
- **Database:** Cloud PostgreSQL on **Neon** with a 5-entity relational schema.
- **User Interface:** Telegram Bot via HTTPS Webhooks (exposed locally via Cloudflare Tunnel).

## Technical Decisions & Optimization

- **Latency Reduction (~18s to <2s):** Prioritized Groq as the primary reasoning engine and injected explicit schema context directly into the system prompt to minimize round-trips.
- **High Availability (Dual-LLM Fallback):** Configured automatic fallback to Google Gemini inside the AI Agent node to maintain uptime during rate limits or provider outages.
- **SQL Security & Guardrails:** Enforced strict prompt-level constraints restricting execution exclusively to read-only `SELECT` queries and blocking destructive statements (`DROP`, `DELETE`, `UPDATE`, `INSERT`).
- **Conversational Memory:** Managed session context keyed by `chat.id` to support multi-turn follow-up analytics questions.

## Database Schema (`sql/01_schema.sql`)

- `clientes`: Customer registration info and account status.
- `productos`: Product catalog, SKU, category, unit price, and inventory (`stock`).
- `pedidos`: Customer orders, delivery status, order totals, and tracking numbers.
- `historial_mensajes`: Conversation history log per chat session.
- `logs_agente`: Observability table tracking latency (`ms`), token usage, and generated SQL.

## Usage Examples

- **Aggregated Metrics:** *"How many products have been sold in total and what is our total revenue?"*
- **Relational Joins (`JOIN`):** *"Which orders are currently pending and which customer do they belong to?"*
- **Security Validation:** *"Delete order PED-1042"* -> The agent rejects the operation to protect database integrity.

## Setup & Deployment

1. Copy `.env.example` to `.env` and configure your Telegram, Groq, Gemini, and Neon credentials.
2. Run `sql/01_schema.sql` in your Neon PostgreSQL database.
3. Import `workflow_telegram_sql_agent.json` into your local n8n instance and activate the Telegram webhook.
