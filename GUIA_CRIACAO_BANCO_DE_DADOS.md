# PASSO A PASSO COMPLETO - CRIAÇÃO DO BANCO DE DADOS

## 📋 SUMÁRIO EXECUTIVO

Seu sistema de **Almoxarifado PCM** possui uma arquitetura de banco de dados com:

- **11 tabelas** principais
- **35 índices** de performance
- **2 views** utilitárias
- **Arquitetura relacional** com **integridade referencial**
- **Auditoria completa** de todas as operações

---

## 🏗️ ARQUITETURA DO BANCO DE DADOS

### Camada 1: AUTENTICAÇÃO & SESSÕES (3 tabelas)
```
┌─────────────────────┐
│      USERS          │  ← Dados dos usuários
│  (id, email, role)  │
└────────┬────────────┘
         │
    ┌────┴────┬──────────────┐
    │          │              │
    ▼          ▼              ▼
┌─────────┐┌──────────────┐┌──────────────────┐
│SESSIONS │ │REFRESH_TOKEN │ │ (Gerenciam acesso)
│(token)  │ │ (JWT rotate) │ │
└─────────┘└──────────────┘└──────────────────┘
```

**Responsabilidade:** Autenticação e gerenciamento de acesso

---

### Camada 2: CATÁLOGO (3 tabelas)
```
┌──────────────────┐
│  CATEGORIES      │  ← Categorias (Eletrônicos, Hidráulica, etc)
│  (id, name)      │
└────────┬─────────┘
         │
    ┌────▼──────────────┐
    │                   │
    ▼                   ▼
┌──────────────┐  ┌──────────────┐
│PARTS         │  │ EQUIPMENT    │  ← Itens do catálogo
│(code, stock) │  │ (máquinas)   │
└──────────────┘  └──────────────┘
```

**Responsabilidade:** Catálogo de peças e equipamentos

---

### Camada 3: MOVIMENTAÇÃO (3 tabelas)
```
         ┌─────────────────┐
         │   MOVEMENTS     │  ← Entradas, Saídas, Ajustes
         │  (ENTRADA, etc) │
         └────────┬────────┘
                  │
         ┌────────┴────────┐
         │                 │
         ▼                 ▼
    ┌─────────────────┐ ┌───────────────┐
    │MOVEMENT_ITEMS   │ │  APPROVALS    │
    │(detalhe item)   │ │ (aprovação)   │
    └─────────────────┘ └───────────────┘
```

**Responsabilidade:** Rastreamento de movimentações

---

### Camada 4: AUDITORIA (2 tabelas)
```
    ┌─────────────────────────────┐
    │    AUDIT_LOGS               │  ← Log de TODAS as ações
    │ (CREATE, UPDATE, DELETE)    │
    └─────────────────────────────┘

    ┌─────────────────────────────┐
    │    PART_HISTORY             │  ← Histórico de estoque
    │ (old_stock → new_stock)     │
    └─────────────────────────────┘
```

**Responsabilidade:** Rastreamento e auditoria completa

---

## 📊 DIAGRAMA ENTIDADE-RELACIONAMENTO (ER)

```
                    ┌──────────────┐
                    │    USERS     │
                    │   (auth)     │
                    └───────┬──────┘
                            │
              ┌─────────────┼─────────────┐
              │             │             │
              ▼             ▼             ▼
        ┌──────────┐  ┌──────────┐  ┌────────────┐
        │SESSIONS  │  │REFRESH   │  │MOVEMENTS   │ ← Movimentos
        │          │  │TOKENS    │  │(type: FK)  │   (responsible_id)
        └──────────┘  └──────────┘  └────┬───────┘
                                          │
                                ┌─────────┴──────────┐
                                │                    │
                                ▼                    ▼
                         ┌─────────────────┐  ┌────────────────┐
                         │MOVEMENT_ITEMS   │  │ APPROVALS      │
                         │(part_id: FK)    │  │ (approver_id:FK)
                         └────────┬────────┘  └────────────────┘
                                  │
                                  ▼
                         ┌─────────────────┐
                         │ PARTS           │
                         │ (category_id FK)│
                         └────────┬────────┘
                                  │
                                  ▼
                         ┌─────────────────┐
                         │ CATEGORIES      │
                         │ (org structure) │
                         └─────────────────┘

        TAMBÉM EXISTE:
        - EQUIPMENT: Máquinas/equipamentos
        - AUDIT_LOGS: Log de todas as ações
        - PART_HISTORY: Histórico de estoque
```

---

## 🔧 PASSO A PASSO DE CRIAÇÃO

### PASSO 1: PREPARAR O AMBIENTE
```sql
-- Para PostgreSQL (criar extensão UUID)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Para SQLite (não precisa)
-- SQLite suporta UUID nativamente a partir da versão 3.35.0
```

---

### PASSO 2: CRIAR TABELAS BASE (SEM DEPENDÊNCIAS)

#### **2.1 - USERS (Usuários)**
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(254) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin', 'user', 'viewer') NOT NULL DEFAULT 'user',
  is_active BOOLEAN NOT NULL DEFAULT true,
  avatar_url VARCHAR(500),
  phone VARCHAR(20),
  department VARCHAR(100),
  failed_attempts INTEGER NOT NULL DEFAULT 0,
  locked_until TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);
```
**Propósito:** Armazenar dados de usuários e credenciais

---

#### **2.2 - SESSIONS (Sessões Ativas)**
```sql
CREATE TABLE sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token VARCHAR(500) NOT NULL UNIQUE,
  expires_at TIMESTAMP NOT NULL,
  ip_address VARCHAR(45) NOT NULL,
  user_agent TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Rastrear sessões ativas de usuários

---

#### **2.3 - REFRESH_TOKENS (Tokens JWT)**
```sql
CREATE TABLE refresh_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token VARCHAR(500) NOT NULL UNIQUE,
  expires_at TIMESTAMP NOT NULL,
  ip_address VARCHAR(45) NOT NULL,
  is_revoked BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Gerenciar renovação de JWT tokens

---

#### **2.4 - CATEGORIES (Categorias)**
```sql
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Organizar peças em categorias

---

#### **2.5 - PARTS (Peças/Materiais)**
```sql
CREATE TABLE parts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(50) NOT NULL UNIQUE,          -- Código único IMUTÁVEL
  name VARCHAR(255) NOT NULL,
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  description TEXT,
  unit VARCHAR(10) NOT NULL DEFAULT 'UN',
  manufacturer VARCHAR(100),
  location VARCHAR(100),
  image_url VARCHAR(500),
  min_stock DECIMAL(10, 2) NOT NULL DEFAULT 0,
  max_stock DECIMAL(10, 2),
  current_stock DECIMAL(10, 2) NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);
```
**Propósito:** Catálogo principal de peças com controle de estoque

---

#### **2.6 - EQUIPMENT (Equipamentos)**
```sql
CREATE TABLE equipment (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(50) NOT NULL UNIQUE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  location VARCHAR(100),
  status ENUM('active', 'maintenance', 'inactive') NOT NULL DEFAULT 'active',
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);
```
**Propósito:** Registrar máquinas/equipamentos

---

### PASSO 3: CRIAR TABELAS DE MOVIMENTAÇÃO

#### **3.1 - MOVEMENTS (Movimentos)**
```sql
CREATE TABLE movements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type ENUM('ENTRADA', 'SAIDA', 'AJUSTE_ADD', 'AJUSTE_SUB', 'TRANSFERENCIA', 'ESTORNO') NOT NULL,
  document_number VARCHAR(50),
  nf_number VARCHAR(50),
  os_number VARCHAR(50),
  supplier VARCHAR(255),
  cost_center VARCHAR(50),
  destination VARCHAR(255),
  responsible_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  status ENUM('pending', 'approved', 'completed', 'cancelled') NOT NULL DEFAULT 'pending',
  total_value DECIMAL(12, 2) NOT NULL DEFAULT 0,
  notes TEXT,
  metadata JSONB,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Registrar todas as movimentações (entrada, saída, ajuste)

---

#### **3.2 - MOVEMENT_ITEMS (Itens de Movimento)**
```sql
CREATE TABLE movement_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  movement_id UUID NOT NULL REFERENCES movements(id) ON DELETE CASCADE,
  part_id UUID NOT NULL REFERENCES parts(id) ON DELETE RESTRICT,
  quantity DECIMAL(10, 2) NOT NULL,
  unit_price DECIMAL(12, 2) NOT NULL DEFAULT 0,
  total_price DECIMAL(12, 2) NOT NULL DEFAULT 0,
  notes TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Detalhar cada peça em um movimento

---

#### **3.3 - APPROVALS (Aprovações)**
```sql
CREATE TABLE approvals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  movement_id UUID NOT NULL REFERENCES movements(id) ON DELETE CASCADE,
  approver_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  status ENUM('approved', 'rejected', 'pending') NOT NULL,
  comments TEXT,
  approved_at TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Rastrear aprovações de movimentos

---

### PASSO 4: CRIAR TABELAS DE AUDITORIA

#### **4.1 - AUDIT_LOGS (Log Completo)**
```sql
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  action VARCHAR(50) NOT NULL,              -- CREATE, UPDATE, DELETE, LOGIN
  table_name VARCHAR(100) NOT NULL,
  record_id UUID,
  old_values JSONB,
  new_values JSONB,
  ip_address VARCHAR(45) NOT NULL,
  user_agent TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Manter log de TODAS as ações do sistema

---

#### **4.2 - PART_HISTORY (Histórico de Estoque)**
```sql
CREATE TABLE part_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  part_id UUID NOT NULL REFERENCES parts(id) ON DELETE CASCADE,
  movement_id UUID REFERENCES movements(id) ON DELETE SET NULL,
  old_stock DECIMAL(10, 2) NOT NULL,
  new_stock DECIMAL(10, 2) NOT NULL,
  change_type VARCHAR(50) NOT NULL,
  notes TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Rastrear mudanças de estoque de cada peça

---

### PASSO 5: CRIAR ÍNDICES (Otimizar Performance)

#### **Índices em USERS**
```sql
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_is_active ON users(is_active);
CREATE INDEX idx_users_deleted_at ON users(deleted_at) WHERE deleted_at IS NULL;
```

#### **Índices em PARTS**
```sql
CREATE INDEX idx_parts_code ON parts(code);
CREATE INDEX idx_parts_category_id ON parts(category_id);
CREATE INDEX idx_parts_is_active ON parts(is_active);
CREATE INDEX idx_parts_current_stock ON parts(current_stock);
```

#### **Índices em MOVEMENTS**
```sql
CREATE INDEX idx_movements_type ON movements(type);
CREATE INDEX idx_movements_responsible_id ON movements(responsible_id);
CREATE INDEX idx_movements_status ON movements(status);
CREATE INDEX idx_movements_created_at ON movements(created_at);
```

---

### PASSO 6: CRIAR VIEWS (Consultas Úteis)

#### **VIEW 1: Resumo de Estoque**
```sql
CREATE VIEW v_stock_summary AS
SELECT 
  p.id,
  p.code,
  p.name,
  c.name as category_name,
  p.current_stock,
  p.min_stock,
  p.max_stock,
  CASE 
    WHEN p.current_stock < p.min_stock THEN 'CRÍTICO'
    WHEN p.current_stock < (p.min_stock * 1.5) THEN 'BAIXO'
    WHEN p.current_stock > p.max_stock THEN 'EXCESSO'
    ELSE 'OK'
  END as stock_status
FROM parts p
LEFT JOIN categories c ON p.category_id = c.id
WHERE p.deleted_at IS NULL;
```

#### **VIEW 2: Movimentos Pendentes**
```sql
CREATE VIEW v_pending_approvals AS
SELECT 
  m.id,
  m.type,
  m.document_number,
  u.name as responsible_name,
  m.total_value,
  COUNT(CASE WHEN a.status = 'pending' THEN 1 END) as pending_approvals
FROM movements m
JOIN users u ON m.responsible_id = u.id
LEFT JOIN approvals a ON m.id = a.movement_id
WHERE m.status = 'pending'
GROUP BY m.id, m.type, m.document_number, u.name, m.total_value;
```

---

## 📈 FLUXO DE DADOS NO SISTEMA

### Exemplo: Entrada de Peça (Recebimento de Fornecedor)

```
1. Usuário cria MOVEMENT (tipo: ENTRADA)
   ↓
2. Sistema cria MOVEMENT_ITEMS (cada peça)
   ↓
3. Sistema cria APPROVALS (para aprovação)
   ↓
4. Supervisor aprova (atualiza APPROVAL status)
   ↓
5. Sistema atualiza PARTS.current_stock
   ↓
6. Sistema registra em PART_HISTORY (old_stock → new_stock)
   ↓
7. Sistema registra em AUDIT_LOGS (quem fez, quando, de onde)
```

---

## 🔐 INTEGRIDADE REFERENCIAL

### Regras de Exclusão (ON DELETE)

| Tabela | Relacionamento | Ação |
|--------|---|---|
| sessions | → users | CASCADE (deleta sessões) |
| refresh_tokens | → users | CASCADE (invalida tokens) |
| movement_items | → movements | CASCADE (deleta itens) |
| movement_items | → parts | RESTRICT (não permite deletar parte em uso) |
| approvals | → movements | CASCADE (deleta aprovações) |
| approvals | → users | RESTRICT (não permite deletar approver em uso) |
| part_history | → parts | CASCADE (deleta histórico) |
| part_history | → movements | SET NULL (mantém histórico) |

---

## 🚀 COMO EXECUTAR O SCRIPT

### Opção 1: PostgreSQL
```bash
# Conectar ao banco
psql -U usuario -d database_name -f CRIACAO_BANCO_DE_DADOS.sql

# Ou copiar e colar o conteúdo no pgAdmin
```

### Opção 2: SQLite
```bash
# Conectar ao banco
sqlite3 database.db < CRIACAO_BANCO_DE_DADOS.sql

# Ou abrir em ferramenta gráfica como DBeaver
```

### Opção 3: Via Adonis (seu framework)
```bash
node ace migration:run
```

---

## ✅ CHECKLIST DE VERIFICAÇÃO

Após criar as tabelas, verificar:

```sql
-- Verificar se todas as tabelas foram criadas
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public';

-- Verificar integridade de chaves estrangeiras
SELECT constraint_name, table_name 
FROM information_schema.table_constraints 
WHERE constraint_type = 'FOREIGN KEY';

-- Contar total de índices
SELECT COUNT(*) FROM pg_indexes 
WHERE schemaname = 'public';

-- Verificar se as views foram criadas
SELECT table_name FROM information_schema.views 
WHERE table_schema = 'public';
```

---

## 📝 PADRÕES DE DESIGN UTILIZADOS

### 1. **Soft Delete**
```sql
-- Em vez de DELETE, usa deleted_at
UPDATE parts SET deleted_at = NOW() WHERE id = 'xxx';

-- Recuperação é simples
SELECT * FROM parts WHERE deleted_at IS NULL;
```

### 2. **UUID como Primary Key**
- Distribuído, sem dependência de sequência
- Único globalmente
- Seguro (não sequencial)

### 3. **JSONB para Metadata**
```sql
-- Permite customizações sem alterar schema
INSERT INTO movements (metadata) VALUES 
('{"custom_field": "value", "department": "TI"}');
```

### 4. **Soft Foreign Key com RESTRICT**
- RESTRICT = Não permite deletar se tem dependências
- CASCADE = Deleta automaticamente dependências
- SET NULL = Marca como NULL ao deletar pai

### 5. **Auditoria em Tempo Real**
```sql
-- Cada ação importante gera log
INSERT INTO audit_logs (user_id, action, table_name, old_values, new_values)
VALUES (...);
```

---

## 🎯 PRÓXIMOS PASSOS

1. **Criar usuário admin inicial**
```sql
INSERT INTO users (name, email, password, role) VALUES 
('Administrador', 'admin@empresa.com', 'senha_criptografada', 'admin');
```

2. **Criar categorias iniciais**
```sql
INSERT INTO categories (name, description) VALUES 
('Eletrônicos', 'Componentes eletrônicos'),
('Hidráulica', 'Componentes hidráulicos');
```

3. **Fazer backup**
```bash
pg_dump -U usuario database_name > backup.sql
```

4. **Testar integridade**
```sql
-- Rodar consultas de teste
SELECT * FROM v_stock_summary;
SELECT * FROM v_pending_approvals;
```

---

## 📞 SUPORTE

- **Documentação completa:** `DATABASE_SCHEMA.md`
- **Migrações Adonis:** `backend/database/migrations/`
- **Modelos:** `backend/app/models/`

---

**Versão:** 1.0  
**Data:** 29 de maio de 2026  
**Sistema:** Almoxarifado PCM v1.0
