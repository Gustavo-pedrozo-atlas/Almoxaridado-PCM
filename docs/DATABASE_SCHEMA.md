# Almoxarifado PCM - Database Schema Documentation

## Overview

This document describes the complete database schema for the Almoxarifado PCM enterprise warehouse management system.

## Entity Relationship Diagram

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│     users       │    │    sessions     │    │  refresh_tokens │
├─────────────────┤    ├─────────────────┤    ├─────────────────┤
│ id (PK)         │    │ id (PK)         │    │ id (PK)         │
│ name            │    │ user_id (FK)    │◄───│ user_id (FK)    │
│ email (U)       │    │ token (U)       │    │ token (U)       │
│ password        │    │ expires_at      │    │ expires_at      │
│ role            │    │ ip_address      │    │ ip_address      │
│ is_active       │    │ user_agent      │    │ is_revoked      │
│ avatar_url      │    │ created_at      │    │ created_at      │
│ phone           │    │ updated_at      │    │ updated_at      │
│ department      │    └─────────────────┘    └─────────────────┘
│ failed_attempts │
│ locked_until    │    ┌─────────────────┐    ┌─────────────────┐
│ created_at      │    │   categories    │    │     parts       │
│ updated_at      │    ├─────────────────┤    ├─────────────────┤
│ deleted_at      │    │ id (PK)         │    │ id (PK)         │
└─────────────────┘    │ name            │    │ code (U)        │
         │             │ description     │    │ name            │
         │             │ is_active       │    │ category_id(FK) │
         │             │ created_at      │    │ description     │
         │             │ updated_at      │    │ unit            │
         │             └─────────────────┘    │ image_url       │
         │                       │            │ location        │
         │                       │            │ min_stock       │
         │                       ▼            │ max_stock       │
         │             ┌─────────────────┐    │ current_stock   │
         │             │    equipment    │    │ manufacturer    │
         │             ├─────────────────┤    │ is_active       │
         │             │ id (PK)         │    │ created_at      │
         │             │ name            │    │ updated_at      │
         │             │ code (U)        │    │ deleted_at      │
         │             │ description     │    └─────────────────┘
         │             │ location        │             │
         │             │ status          │             │
         │             │ is_active       │             │
         │             │ created_at      │             │
         │             │ updated_at      │             │
         │             │ deleted_at      │             │
         │             └─────────────────┘             │
         │                       │                     │
         │                       │                     │
         ▼                       ▼                     ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│    movements    │    │ movement_items  │    │    approvals    │
├─────────────────┤    ├─────────────────┤    ├─────────────────┤
│ id (PK)         │    │ id (PK)         │    │ id (PK)         │
│ type            │    │ movement_id(FK) │    │ movement_id(FK) │
│ document_number │    │ part_id (FK)    │    │ approver_id(FK) │
│ nf_number       │    │ quantity        │    │ status          │
│ os_number       │    │ unit_price      │    │ comments        │
│ supplier        │    │ total_price     │    │ approved_at     │
│ cost_center     │    │ notes           │    │ created_at      │
│ destination     │    │ created_at      │    │ updated_at      │
│ responsible_id  │    │ updated_at      │    └─────────────────┘
│ (FK)            │    └─────────────────┘
│ status          │             │
│ total_value     │             │
│ notes           │             │
│ metadata        │             │
│ created_at      │             │
│ updated_at      │             │
└─────────────────┘             │
         │                       │
         │                       │
         ▼                       ▼
┌─────────────────┐    ┌─────────────────┐
│    audit_logs   │    │   part_history  │
├─────────────────┤    ├─────────────────┤
│ id (PK)         │    │ id (PK)         │
│ user_id (FK)    │    │ part_id (FK)    │
│ action          │    │ movement_id(FK) │
│ table_name      │    │ old_stock       │
│ record_id       │    │ new_stock       │
│ old_values      │    │ change_type     │
│ new_values      │    │ notes           │
│ ip_address      │    │ created_at      │
│ user_agent      │    └─────────────────┘
│ created_at      │
└─────────────────┘
```

## Tables Description

### 1. users
Stores user information for authentication and authorization.

| Column          | Type      | Constraints              | Description                    |
|-----------------|-----------|--------------------------|--------------------------------|
| id              | UUID      | PRIMARY KEY              | Unique identifier              |
| name            | VARCHAR   | NOT NULL                 | User full name                 |
| email           | VARCHAR   | UNIQUE, NOT NULL         | User email (login)             |
| password        | VARCHAR   | NOT NULL                 | Hashed password (bcrypt)       |
| role            | ENUM      | NOT NULL                 | admin, user, viewer            |
| is_active       | BOOLEAN   | DEFAULT true             | Account status                 |
| avatar_url      | VARCHAR   | NULLABLE                 | Profile picture URL            |
| phone           | VARCHAR   | NULLABLE                 | Contact phone                  |
| department      | VARCHAR   | NULLABLE                 | Department name                |
| failed_attempts | INTEGER   | DEFAULT 0                | Failed login attempts          |
| locked_until    | TIMESTAMP | NULLABLE                 | Lockout expiration             |
| created_at      | TIMESTAMP | DEFAULT NOW()            | Creation timestamp             |
| updated_at      | TIMESTAMP | DEFAULT NOW()            | Update timestamp               |
| deleted_at      | TIMESTAMP | NULLABLE                 | Soft delete timestamp          |

### 2. sessions
Stores active user sessions.

| Column     | Type      | Constraints              | Description                    |
|------------|-----------|--------------------------|--------------------------------|
| id         | UUID      | PRIMARY KEY              | Unique identifier              |
| user_id    | UUID      | FOREIGN KEY → users.id   | Associated user                |
| token      | VARCHAR   | UNIQUE, NOT NULL         | Session token                  |
| expires_at | TIMESTAMP | NOT NULL                 | Session expiration             |
| ip_address | VARCHAR   | NOT NULL                 | Client IP address              |
| user_agent | TEXT      | NOT NULL                 | Browser/Device info            |
| created_at | TIMESTAMP | DEFAULT NOW()            | Creation timestamp             |
| updated_at | TIMESTAMP | DEFAULT NOW()            | Update timestamp               |

### 3. refresh_tokens
Stores JWT refresh tokens for token rotation.

| Column       | Type      | Constraints              | Description                    |
|--------------|-----------|--------------------------|--------------------------------|
| id           | UUID      | PRIMARY KEY              | Unique identifier              |
| user_id      | UUID      | FOREIGN KEY → users.id   | Associated user                |
| token        | VARCHAR   | UNIQUE, NOT NULL         | Refresh token hash             |
| expires_at   | TIMESTAMP | NOT NULL                 | Token expiration               |
| ip_address   | VARCHAR   | NOT NULL                 | Client IP address              |
| is_revoked   | BOOLEAN   | DEFAULT false            | Revocation status              |
| created_at   | TIMESTAMP | DEFAULT NOW()            | Creation timestamp             |
| updated_at   | TIMESTAMP | DEFAULT NOW()            | Update timestamp               |

### 4. categories
Stores part/material categories.

| Column      | Type      | Constraints              | Description                    |
|-------------|-----------|--------------------------|--------------------------------|
| id          | UUID      | PRIMARY KEY              | Unique identifier              |
| name        | VARCHAR   | UNIQUE, NOT NULL         | Category name                  |
| description | TEXT      | NULLABLE                 | Category description           |
| is_active   | BOOLEAN   | DEFAULT true             | Category status                |
| created_at  | TIMESTAMP | DEFAULT NOW()            | Creation timestamp             |
| updated_at  | TIMESTAMP | DEFAULT NOW()            | Update timestamp               |

### 5. parts
Stores parts/materials inventory items.

| Column        | Type      | Constraints                    | Description                    |
|---------------|-----------|--------------------------------|--------------------------------|
| id            | UUID      | PRIMARY KEY                    | Unique identifier              |
| code          | VARCHAR   | UNIQUE, NOT NULL               | Part code (immutable)          |
| name          | VARCHAR   | NOT NULL                       | Part name                      |
| category_id   | UUID      | FOREIGN KEY → categories.id    | Part category                  |
| description   | TEXT      | NULLABLE                       | Detailed description           |
| unit          | VARCHAR   | DEFAULT 'UN'                   | Unit of measurement            |
| image_url     | VARCHAR   | NULLABLE                       | Product image URL              |
| location      | VARCHAR   | NULLABLE                       | Warehouse location             |
| min_stock     | DECIMAL   | DEFAULT 0                      | Minimum stock level            |
| max_stock     | DECIMAL   | NULLABLE                       | Maximum stock level            |
| current_stock | DECIMAL   | DEFAULT 0                      | Current stock balance          |
| manufacturer  | VARCHAR   | NULLABLE                       | Manufacturer name              |
| is_active     | BOOLEAN   | DEFAULT true                   | Part status                    |
| created_at    | TIMESTAMP | DEFAULT NOW()                  | Creation timestamp             |
| updated_at    | TIMESTAMP | DEFAULT NOW()                  | Update timestamp               |
| deleted_at    | TIMESTAMP | NULLABLE                       | Soft delete timestamp          |

### 6. equipment
Stores equipment/assets that use parts.

| Column      | Type      | Constraints              | Description                    |
|-------------|-----------|--------------------------|--------------------------------|
| id          | UUID      | PRIMARY KEY              | Unique identifier              |
| name        | VARCHAR   | NOT NULL                 | Equipment name                 |
| code        | VARCHAR   | UNIQUE, NOT NULL         | Equipment code                 |
| description | TEXT      | NULLABLE                 | Equipment description          |
| location    | VARCHAR   | NULLABLE                 | Physical location              |
| status      | ENUM      | DEFAULT 'active'         | active, maintenance, inactive  |
| is_active   | BOOLEAN   | DEFAULT true             | Equipment status               |
| created_at  | TIMESTAMP | DEFAULT NOW()            | Creation timestamp             |
| updated_at  | TIMESTAMP | DEFAULT NOW()            | Update timestamp               |
| deleted_at  | TIMESTAMP | NULLABLE                 | Soft delete timestamp          |

### 7. movements
Stores stock movements (entries, exits, adjustments).

| Column          | Type      | Constraints              | Description                    |
|-----------------|-----------|--------------------------|--------------------------------|
| id              | UUID      | PRIMARY KEY              | Unique identifier              |
| type            | ENUM      | NOT NULL                 | ENTRADA, SAIDA, AJUSTE_ADD,  |
|                 |           |                          | AJUSTE_SUB, TRANSFERENCIA,   |
|                 |           |                          | ESTORNO                        |
| document_number | VARCHAR   | NULLABLE                 | External document number       |
| nf_number       | VARCHAR   | NULLABLE                 | Invoice number (NF)            |
| os_number       | VARCHAR   | NULLABLE                 | Service order number (OS)      |
| supplier        | VARCHAR   | NULLABLE                 | Supplier name                  |
| cost_center     | VARCHAR   | NULLABLE                 | Cost center                    |
| destination     | VARCHAR   | NULLABLE                 | Destination location           |
| responsible_id  | UUID      | FOREIGN KEY → users.id   | Responsible user               |
| status          | ENUM      | DEFAULT 'pending'        | pending, approved, completed,  |
|                 |           |                          | cancelled                      |
| total_value     | DECIMAL   | DEFAULT 0                | Total movement value           |
| notes           | TEXT      | NULLABLE                 | Additional notes               |
| metadata        | JSONB     | NULLABLE                 | Additional metadata            |
| created_at      | TIMESTAMP | DEFAULT NOW()            | Creation timestamp             |
| updated_at      | TIMESTAMP | DEFAULT NOW()            | Update timestamp               |

### 8. movement_items
Stores individual items in each movement.

| Column       | Type      | Constraints                      | Description                    |
|--------------|-----------|----------------------------------|--------------------------------|
| id           | UUID      | PRIMARY KEY                      | Unique identifier              |
| movement_id  | UUID      | FOREIGN KEY → movements.id       | Parent movement                |
| part_id      | UUID      | FOREIGN KEY → parts.id           | Part reference                 |
| quantity     | DECIMAL   | NOT NULL, CHECK > 0              | Quantity moved                 |
| unit_price   | DECIMAL   | DEFAULT 0                        | Price per unit                 |
| total_price  | DECIMAL   | DEFAULT 0                        | Total line price               |
| notes        | TEXT      | NULLABLE                         | Line-specific notes            |
| created_at   | TIMESTAMP | DEFAULT NOW()                    | Creation timestamp             |
| updated_at   | TIMESTAMP | DEFAULT NOW()                    | Update timestamp               |

### 9. approvals
Stores approval workflow records.

| Column       | Type      | Constraints                      | Description                    |
|--------------|-----------|----------------------------------|--------------------------------|
| id           | UUID      | PRIMARY KEY                      | Unique identifier              |
| movement_id  | UUID      | FOREIGN KEY → movements.id       | Movement to approve            |
| approver_id  | UUID      | FOREIGN KEY → users.id           | Approver user                  |
| status       | ENUM      | NOT NULL                         | approved, rejected, pending    |
| comments     | TEXT      | NULLABLE                         | Approval comments              |
| approved_at  | TIMESTAMP | NULLABLE                         | Approval timestamp             |
| created_at   | TIMESTAMP | DEFAULT NOW()                    | Creation timestamp             |
| updated_at   | TIMESTAMP | DEFAULT NOW()                    | Update timestamp               |

### 10. audit_logs
Stores complete audit trail of all actions.

| Column     | Type      | Constraints              | Description                    |
|------------|-----------|--------------------------|--------------------------------|
| id         | UUID      | PRIMARY KEY              | Unique identifier              |
| user_id    | UUID      | FOREIGN KEY → users.id   | Acting user                    |
| action     | VARCHAR   | NOT NULL                 | CREATE, UPDATE, DELETE, LOGIN  |
| table_name | VARCHAR   | NOT NULL                 | Affected table                 |
| record_id  | UUID      | NULLABLE                 | Affected record ID             |
| old_values | JSONB     | NULLABLE                 | Previous values                |
| new_values | JSONB     | NULLABLE                 | New values                     |
| ip_address | VARCHAR   | NOT NULL                 | Client IP address              |
| user_agent | TEXT      | NULLABLE                 | Browser/Device info            |
| created_at | TIMESTAMP | DEFAULT NOW()            | Action timestamp               |

### 11. part_history
Stores historical stock changes for parts.

| Column      | Type      | Constraints                      | Description                    |
|-------------|-----------|----------------------------------|--------------------------------|
| id          | UUID      | PRIMARY KEY                      | Unique identifier              |
| part_id     | UUID      | FOREIGN KEY → parts.id           | Part reference                 |
| movement_id | UUID      | FOREIGN KEY → movements.id       | Related movement               |
| old_stock   | DECIMAL   | NOT NULL                         | Stock before change            |
| new_stock   | DECIMAL   | NOT NULL                         | Stock after change             |
| change_type | VARCHAR   | NOT NULL                         | Type of change                 |
| notes       | TEXT      | NULLABLE                         | Change notes                   |
| created_at  | TIMESTAMP | DEFAULT NOW()                    | Change timestamp               |

## Indexes

### Performance Indexes

```sql
-- Users
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_is_active ON users(is_active);
CREATE INDEX idx_users_deleted_at ON users(deleted_at) WHERE deleted_at IS NULL;

-- Sessions
CREATE INDEX idx_sessions_user_id ON sessions(user_id);
CREATE INDEX idx_sessions_token ON sessions(token);
CREATE INDEX idx_sessions_expires_at ON sessions(expires_at);

-- Refresh Tokens
CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token ON refresh_tokens(token);
CREATE INDEX idx_refresh_tokens_is_revoked ON refresh_tokens(is_revoked);

-- Parts
CREATE INDEX idx_parts_code ON parts(code);
CREATE INDEX idx_parts_category_id ON parts(category_id);
CREATE INDEX idx_parts_is_active ON parts(is_active);
CREATE INDEX idx_parts_deleted_at ON parts(deleted_at) WHERE deleted_at IS NULL;
CREATE INDEX idx_parts_current_stock ON parts(current_stock);

-- Movements
CREATE INDEX idx_movements_type ON movements(type);
CREATE INDEX idx_movements_responsible_id ON movements(responsible_id);
CREATE INDEX idx_movements_status ON movements(status);
CREATE INDEX idx_movements_created_at ON movements(created_at);

-- Movement Items
CREATE INDEX idx_movement_items_movement_id ON movement_items(movement_id);
CREATE INDEX idx_movement_items_part_id ON movement_items(part_id);

-- Audit Logs
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_table_name ON audit_logs(table_name);
CREATE INDEX idx_audit_logs_record_id ON audit_logs(record_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

-- Part History
CREATE INDEX idx_part_history_part_id ON part_history(part_id);
CREATE INDEX idx_part_history_movement_id ON part_history(movement_id);
CREATE INDEX idx_part_history_created_at ON part_history(created_at);
```

## Triggers

### Stock Balance Trigger

```sql
CREATE OR REPLACE FUNCTION update_part_stock()
RETURNS TRIGGER AS $$
BEGIN
  -- Update current_stock based on movement items
  UPDATE parts 
  SET current_stock = current_stock + NEW.quantity
  WHERE id = NEW.part_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_stock_after_movement_item
AFTER INSERT ON movement_items
FOR EACH ROW
EXECUTE FUNCTION update_part_stock();
```

## Constraints

### Business Rules Enforced at Database Level

1. **Stock cannot be negative**: CHECK constraint on parts.current_stock >= 0
2. **Movement quantity must be positive**: CHECK constraint on movement_items.quantity > 0
3. **Soft delete pattern**: All deletable tables use deleted_at timestamp
4. **Audit trail**: All changes logged in audit_logs
5. **Stock history**: All stock changes recorded in part_history

## Data Retention

- **audit_logs**: Retained indefinitely for compliance
- **part_history**: Retained for 5 years
- **sessions**: Auto-cleanup of expired sessions
- **refresh_tokens**: Auto-cleanup of expired/revoked tokens
- **movements**: Retained indefinitely for traceability