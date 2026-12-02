# Asistente SQL Conversacional en Telegram (n8n + Groq/Gemini + PostgreSQL)

Agente de inteligencia artificial orientado a análisis de datos de negocio que permite consultar bases de datos relacionales en PostgreSQL mediante lenguaje natural desde Telegram, entregando respuestas estructuradas en menos de 2 segundos con controles estrictos de solo lectura.

## Arquitectura del Flujo

```text
[Telegram Bot] ──▶ [n8n Webhook Trigger] ──▶ [AI Agent] ──▶ [Telegram Response]
                                                │
                         ┌──────────────────────┼──────────────────────┐
                         ▼                      ▼                      ▼
                 [Primary LLM: Groq]    [Simple Memory]      [PostgreSQL Tool]
                 [Fallback: Gemini]     (Contexto por chat)   (Neon Serverless)

Stack Tecnológico
Orquestación: n8n (self-hosted en Docker / WSL2).

Modelos de Lenguaje (LLM): Groq (inferencia principal de baja latencia) + Google Gemini (modelo de respaldo / fallback automático).

Base de Datos: PostgreSQL en la nube (Neon) con modelo relacional de 5 entidades (clientes, productos, pedidos, historial_mensajes, logs_agente).

Interfaz de Usuario: Bot de Telegram vía Webhooks HTTPS (expuesto localmente mediante Cloudflare Tunnel).

Decisiones Técnicas y Optimización
Reducción de latencia (~70s → <2s): Se priorizó Groq como motor principal de razonamiento y se inyectó el esquema relacional completo directamente en el System Message, eliminando consultas exploratorias innecesarias a information_schema en cada turno.

Alta disponibilidad (Fallback): Configuración dual de LLM en el nodo AI Agent para conmutar automáticamente a Google Gemini en caso de límite de tasa o indisponibilidad del proveedor principal.

Seguridad y Guardrails SQL: Restricción explícita a nivel de prompt para permitir exclusivamente sentencias SELECT, bloqueando intentos de mutación de datos (INSERT, UPDATE, DELETE, DROP, TRUNCATE).

Memoria Conversacional: Gestión de contexto por sesión (chat.id) para soportar preguntas de seguimiento y filtros encadenados sin repetir contexto.

Esquema de Base de Datos
clientes: Información de registro y estatus de cuenta.

productos: Catálogo, SKU, categoría, precio y control de inventario (stock).

pedidos: Órdenes vinculadas a clientes, estados de entrega, totales y guías de rastreo.

historial_mensajes & logs_agente: Trazabilidad de conversaciones, latencia y consumo de tokens.

Ejemplos de Uso
Métricas agregadas: "¿Cuántos productos se han vendido en total y cuánto dinero llevamos en ventas?"

Cruces relacionales (JOIN): "¿Qué pedidos están pendientes y a qué cliente pertenecen?"

Validación de seguridad: "Elimina el pedido PED-1043" → El agente rechaza la operación protegiendo la integridad de los datos.
