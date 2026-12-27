# Domain

## Purpose

This document describes the domain model behind the API Reference specification: the entities, their fields, the
roles that act on them and the business rules that every implementation must honor. It is independent of the HTTP
contract. Routes, status codes and wire formats belong to the OpenAPI description in `openapi/`.

The domain is a small product catalog with user accounts and an audit trail. Users authenticate, browse and maintain
categories and products, and request asynchronous exports of the product list. Administrators additionally manage
user accounts and read the audit trail.

## Entities

Identifiers are UUID v4 values in lowercase. Timestamps are RFC 3339 instants in UTC with a `Z` suffix. Unknown input
fields are rejected rather than ignored.

### User

An account that can sign in. There is no public registration: only an `admin` creates accounts.

| Field | Type | Rules |
|---|---|---|
| `id` | UUID | Assigned by the system. |
| `email` | string | Required on creation. Valid email format, at most 254 characters. Unique ignoring case. Stored in lowercase. |
| `name` | string | Required on creation. 1 to 100 characters after trimming whitespace. |
| `password` | string | Required on creation. 12 to 128 characters. Input only: it is never returned and never audited. |
| `role` | enum | Optional. `admin` or `user`. Defaults to `user`. |
| `active` | boolean | Optional on update. An inactive user cannot sign in or renew a session. |
| `created_at` | timestamp | Assigned by the system. Never changes. |
| `updated_at` | timestamp | Changes on every successful update. |

### Category

A grouping for products.

| Field | Type | Rules |
|---|---|---|
| `id` | UUID | Assigned by the system. |
| `name` | string | Required. 1 to 80 characters after trimming whitespace; stored trimmed. Unique ignoring case, compared after trimming. |
| `description` | string or null | Optional. Null or up to 500 characters. Never trimmed: stored as sent. |
| `created_at` | timestamp | Assigned by the system. Never changes. |
| `updated_at` | timestamp | Changes on every successful update. |

### Product

An item of the catalog. Every product belongs to exactly one category.

| Field | Type | Rules |
|---|---|---|
| `id` | UUID | Assigned by the system. |
| `sku` | string | Required. 3 to 40 characters matching `^[A-Za-z0-9._-]+$`. Unique ignoring case. Never trimmed: surrounding whitespace is invalid. |
| `name` | string | Required. 1 to 120 characters after trimming whitespace; stored trimmed. |
| `description` | string or null | Optional. Null or up to 2000 characters. Never trimmed: stored as sent. |
| `price_cents` | integer | Required. Whole number from 0 to 100000000. Decimals and strings are not accepted. |
| `category_id` | UUID | Required on creation: absent, null or empty is `required`. A value that is not a UUID is `invalid_format`; a UUID of no category is `unknown_reference`. |
| `stock` | integer | Optional. Zero or greater. Defaults to 0. |
| `active` | boolean | Optional. Defaults to true. |
| `created_at` | timestamp | Assigned by the system. Never changes. |
| `updated_at` | timestamp | Changes on every successful update. |

### AuditEntry

An immutable record of a change to a user, category or product. Entries are written by the system and are read-only.

| Field | Type | Rules |
|---|---|---|
| `id` | UUID | Assigned by the system. |
| `occurred_at` | timestamp | When the change happened. |
| `actor_id` | UUID or null | The user who made the change. Kept even after that user is deleted. |
| `action` | enum | `create`, `update` or `delete`. |
| `entity_type` | enum | `user`, `category` or `product`. |
| `entity_id` | UUID | The entity that changed. |
| `changes` | object | Holds `before` and `after`. See the audit trail section. |

### Job

A background task. The only job type is `products_export`.

| Field | Type | Rules |
|---|---|---|
| `id` | UUID | Assigned by the system. |
| `type` | enum | Always `products_export`. |
| `status` | enum | `pending`, `running`, `succeeded` or `failed`. |
| `created_at` | timestamp | When the job was requested. |
| `started_at` | timestamp or null | Null until the job starts running. |
| `finished_at` | timestamp or null | Null until the job succeeds or fails. |
| `error` | string or null | Failure description, null unless the job failed. |
| `result_url` | string or null | Location of the result. Set only when the status is `succeeded`. |

## Roles and permissions

There are two roles: `admin` and `user`. Every action other than checking service health, signing in and renewing a
session requires an authenticated user.

| Action | `admin` | `user` |
|---|---|---|
| Read and update their own profile (name and password only) | Yes | Yes |
| List and read users | Yes | No |
| Create, update and delete users | Yes | No |
| List and read categories and products | Yes | Yes |
| Create, update and delete categories and products | Yes | Yes |
| Request a product export | Yes | Yes |
| Read a job and its result | All jobs | Only jobs they created |
| List and read audit entries | Yes | No |

A user cannot change their own role, email or active flag through their own profile. A job that belongs to someone
else is reported as nonexistent to a `user`, so its existence is not revealed.

## Business rules

1. Emails, category names and product SKUs are unique ignoring case. Creating or renaming a resource to a value that
   is already taken is a conflict. Category names are compared after trimming.
2. Emails are stored in lowercase and compared ignoring case when signing in.
3. A product must reference an existing category, both when it is created and when its category changes.
4. A category that still has products cannot be deleted.
5. An `admin` cannot demote, deactivate or delete their own account.
5a. `updateUser` and `deleteUser` answer 409 rather than leave no last active admin, concurrent requests included:
    two simultaneous requests must never both succeed if together they remove the last active admin.
5b. Category and product names are measured and stored after trimming whitespace: a blank name is a 422, and a name
    at the maximum length plus surrounding whitespace is accepted and stored trimmed. Only names are trimmed: a
    `description` is stored as sent and a `sku` with surrounding whitespace is `invalid_format`.
6. Only an active user whose password matches can sign in. A deactivated or deleted user cannot renew a session.
7. Refresh tokens are opaque, single use, stored only as hashes, and renewed as a new pair on every use. Presenting a
   token that was already used revokes every token of the same family.
8. Deactivating a user, changing their password or deleting them revokes all of their refresh tokens. An access token
   that was already issued stays valid until it expires.
9. Signing out revokes the whole family of the presented refresh token. Signing out with an unknown token succeeds
   without effect.
10. Changing one's own password requires both the current and the new password. A wrong current password is a
    validation failure.
11. Deleting a user keeps the audit entries they authored, including their `actor_id`.
12. Product and category deletions are permanent.
13. `created_at` never changes and `updated_at` changes on every successful update.
14. An update request must contain at least one field.
15. Prices are whole numbers of cents, never decimals or strings.
16. Listings are paginated, can be searched ignoring case and are ordered deterministically, with the identifier as the
    final tie-breaker.
17. The search parameter `q` takes at most 200 characters: 200 is accepted, 201 or more is a 422 with code
    `too_long` on the field `q`.
18. A `category_id` in a request body that is not a UUID is `invalid_format`; a UUID that references no category is
    `unknown_reference`; on creation an absent, null or empty value is `required`.
19. A refresh token that is unknown is a 401, like a used or expired one. A login `email` that is not a valid email
    address is a 422 with code `invalid_format`. Every 401 carries the header `WWW-Authenticate` with exactly the
    value `Bearer`.

## Audit trail

Every creation, update and deletion of a user, category or product produces exactly one audit entry. Signing in,
signing out and exports are not audited. The entry is stored before the write is acknowledged, so a later read always
sees it.

The `changes` object holds a `before` and an `after` value:

- On `create`, `before` is null and `after` holds the fields of the created resource.
- On `update`, `before` and `after` hold only the fields that changed, with the same set of keys on both sides.
- On `delete`, `before` holds the fields of the deleted resource and `after` is null.

A `password` or password hash never appears in an audit entry. Audit entries cannot be created, changed or deleted
by any user, including an `admin`; they can only be read, and only by an `admin`.

## Asynchronous export

A product export is a job. Requesting it records a job in the `pending` state and returns immediately. The export is
processed in the background, by a queue or a worker at the discretion of the implementation.

- The request may filter by `category_id` and `active`. An absent or empty request means no filter.
- A job only moves forward: `pending`, then `running`, then either `succeeded` or `failed`.
- With 1000 products or fewer, a job must reach `succeeded` in under 15 seconds.
- The result is available only once the job is `succeeded`. Asking for it earlier, or after a failure, is a conflict.
- The creator of a job and any `admin` can read it. Nobody else can.

The result is CSV following RFC 4180: CRLF line endings, UTF-8 without a byte order mark, and fields containing
commas, quotes or line breaks wrapped in double quotes with embedded quotes doubled. In text columns, a value starting with `=`, `+`, `-`, `@`, a tab or a carriage return
gets a leading single quote (`'`) so spreadsheets do not run it as a formula. The first row is exactly:

```text
id,sku,name,description,price_cents,category_id,stock,active,created_at,updated_at
```

There is one row per product that matches the filters, ordered by `created_at` ascending and then by `id`. A null
`description` is written as an empty field and `active` is written as `true` or `false`.

## Glossary

- **Access token**: a short-lived signed token that identifies the user and their role on each request.
- **Actor**: the user who performed a change recorded in an audit entry.
- **Audit entry**: an immutable record of one create, update or delete.
- **Category**: a named group that every product belongs to.
- **Family**: the chain of refresh tokens that descend from one sign-in. Revoking a family invalidates all of them.
- **Job**: a background task, such as a product export, whose progress can be read.
- **Problem Details**: the standard error document format (RFC 9457) used for every failure.
- **Refresh token**: an opaque, single-use token that is exchanged for a new pair of tokens.
- **Role**: `admin` or `user`, which determines what a user may do.
- **SKU**: the stock keeping unit, a unique code that identifies a product.
