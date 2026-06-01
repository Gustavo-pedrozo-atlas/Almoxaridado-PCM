# 📋 RESUMO RÁPIDO - ESTRUTURA DO BANCO DE DADOS

## 🎯 O QUE FOI CRIADO

### 📊 11 TABELAS
| # | Tabela | Função |
|---|--------|--------|
| 1️⃣ | **users** | Usuários do sistema |
| 2️⃣ | **sessions** | Sessões ativas |
| 3️⃣ | **refresh_tokens** | Tokens JWT |
| 4️⃣ | **categories** | Categorias de peças |
| 5️⃣ | **parts** | Peças/Materiais |
| 6️⃣ | **equipment** | Equipamentos/Máquinas |
| 7️⃣ | **movements** | Movimentações de estoque |
| 8️⃣ | **movement_items** | Itens de movimento |
| 9️⃣ | **approvals** | Aprovações de movimento |
| 🔟 | **audit_logs** | Log de todas as ações |
| 1️⃣1️⃣ | **part_history** | Histórico de estoque |

---

## 🔑 RELAÇÕES ENTRE TABELAS

```
USERS (Base)
├── SESSIONS (login)
├── REFRESH_TOKENS (autenticação)
├── MOVEMENTS (responsável)
├── APPROVALS (aprovador)
└── AUDIT_LOGS (ação)

CATEGORIES (Organização)
└── PARTS (categoria_id)
    ├── MOVEMENT_ITEMS (part_id)
    └── PART_HISTORY (part_id)

MOVEMENTS (Movimentação)
├── MOVEMENT_ITEMS (movimento_id)
├── APPROVALS (movimento_id)
└── PART_HISTORY (movimento_id)

EQUIPMENT (Independente)
```

---

## 📝 DESCRIÇÃO DE CADA TABELA

### 1️⃣ **USERS** - Usuários do Sistema
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
name                | Texto     | Nome completo
email               | Email     | Email (único)
password            | Texto     | Senha criptografada
role                | enum      | admin / user / viewer
is_active           | Sim/Não   | Conta ativa?
avatar_url          | Link      | Foto do perfil
phone               | Telefone  | Número de telefone
department          | Texto     | Departamento
failed_attempts     | Número    | Tentativas de login falhadas
locked_until        | Data      | Até quando está bloqueado
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
deleted_at          | Data      | Deletado em (soft delete)
```

---

### 2️⃣ **SESSIONS** - Sessões Ativas
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
user_id             | UUID      | Qual usuário (FK)
token               | Texto     | Token da sessão
expires_at          | Data      | Quando expira
ip_address          | IP        | IP do cliente
user_agent          | Texto     | Info do navegador
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
```

---

### 3️⃣ **REFRESH_TOKENS** - Tokens de Renovação
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
user_id             | UUID      | Qual usuário (FK)
token               | Texto     | Token hash
expires_at          | Data      | Quando expira
ip_address          | IP        | IP do cliente
is_revoked          | Sim/Não   | Foi revogado?
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
```

---

### 4️⃣ **CATEGORIES** - Categorias
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
name                | Texto     | Nome (único)
description         | Texto     | Descrição
is_active           | Sim/Não   | Ativa?
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
```

---

### 5️⃣ **PARTS** - Peças/Materiais
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
code                | Texto     | Código (único, imutável)
name                | Texto     | Nome da peça
category_id         | UUID      | Categoria (FK)
description         | Texto     | Descrição
unit                | Texto     | Unidade (UN, KG, M...)
manufacturer        | Texto     | Fabricante
location            | Texto     | Localização no almoxarifado
image_url           | Link      | Foto do produto
min_stock           | Número    | Estoque mínimo
max_stock           | Número    | Estoque máximo
current_stock       | Número    | Estoque atual
is_active           | Sim/Não   | Ativa?
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
deleted_at          | Data      | Deletado em (soft delete)
```

---

### 6️⃣ **EQUIPMENT** - Equipamentos
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
code                | Texto     | Código (único)
name                | Texto     | Nome do equipamento
description         | Texto     | Descrição
location            | Texto     | Localização
status              | enum      | active / maintenance / inactive
is_active           | Sim/Não   | Ativa no sistema?
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
deleted_at          | Data      | Deletado em (soft delete)
```

---

### 7️⃣ **MOVEMENTS** - Movimentações
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
type                | enum      | ENTRADA, SAIDA, AJUSTE_ADD, AJUSTE_SUB, TRANSFERENCIA, ESTORNO
document_number     | Texto     | Número do documento
nf_number           | Texto     | Número da Nota Fiscal
os_number           | Texto     | Número da Ordem de Serviço
supplier            | Texto     | Fornecedor
cost_center         | Texto     | Centro de custo
destination         | Texto     | Destino
responsible_id      | UUID      | Responsável (FK users)
status              | enum      | pending / approved / completed / cancelled
total_value         | Número    | Valor total
notes               | Texto     | Observações
metadata            | JSON      | Dados customizados
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
```

---

### 8️⃣ **MOVEMENT_ITEMS** - Itens de Movimento
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
movement_id         | UUID      | Movimento pai (FK)
part_id             | UUID      | Peça (FK)
quantity            | Número    | Quantidade
unit_price          | Número    | Preço unitário
total_price         | Número    | Total (qty × price)
notes               | Texto     | Observações
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
```

---

### 9️⃣ **APPROVALS** - Aprovações
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
movement_id         | UUID      | Movimento (FK)
approver_id         | UUID      | Quem aprova (FK users)
status              | enum      | approved / rejected / pending
comments            | Texto     | Comentários
approved_at         | Data      | Data da aprovação/rejeição
created_at          | Data      | Criado em
updated_at          | Data      | Atualizado em
```

---

### 🔟 **AUDIT_LOGS** - Auditoria
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
user_id             | UUID      | Qual usuário (FK)
action              | Texto     | CREATE, UPDATE, DELETE, LOGIN
table_name          | Texto     | Tabela afetada
record_id           | UUID      | ID do registro modificado
old_values          | JSON      | Valores antigos
new_values          | JSON      | Valores novos
ip_address          | IP        | IP do cliente
user_agent          | Texto     | Info do navegador
created_at          | Data      | Ação executada em
```

---

### 1️⃣1️⃣ **PART_HISTORY** - Histórico de Estoque
```
Campo               | Tipo      | O que é?
─────────────────────────────────────────
id                  | UUID      | Identificação única
part_id             | UUID      | Peça (FK)
movement_id         | UUID      | Movimento causador (FK)
old_stock           | Número    | Estoque antes
new_stock           | Número    | Estoque depois
change_type         | Texto     | Tipo de mudança
notes               | Texto     | Observações
created_at          | Data      | Registrado em
```

---

## 🎯 CASOS DE USO

### Caso 1: Recebimento de Peça (ENTRADA)
```
1. Criar MOVEMENT (type: ENTRADA)
   ↓
2. Criar MOVEMENT_ITEMS (adicionar peças)
   ↓
3. Criar APPROVALS (para aprovação)
   ↓
4. Aprovar APPROVAL (status: approved)
   ↓
5. Atualizar PARTS (current_stock)
   ↓
6. Criar PART_HISTORY (registro histórico)
   ↓
7. Criar AUDIT_LOGS (quem, quando, de onde)
```

### Caso 2: Saída de Peça (SAIDA)
```
Processo similar ao ENTRADA, mas:
- type: SAIDA
- current_stock diminui
- Pode exigir aprovação (dependendo de regra de negócio)
```

### Caso 3: Ajuste de Estoque (AJUSTE_ADD / AJUSTE_SUB)
```
- Correção manual de estoque
- Requer documentação
- Registra em PART_HISTORY
```

### Caso 4: Login de Usuário
```
1. Validar email/password em USERS
   ↓
2. Se correto: Criar SESSION
   ↓
3. Gerar REFRESH_TOKEN
   ↓
4. Registrar em AUDIT_LOGS (ação: LOGIN)
   ↓
5. Retornar token para cliente
```

---

## 🔐 INTEGRIDADE DOS DADOS

### Soft Delete
- Dados não são deletados, marcados com `deleted_at`
- Permite recuperação
- Mantém auditoria

### Constraints (Regras de Integridade)
| Relacionamento | Ação |
|---|---|
| sessions → users | CASCADE (deleta sessões ao deletar usuário) |
| refresh_tokens → users | CASCADE |
| movement_items → movements | CASCADE |
| movement_items → parts | RESTRICT (não pode deletar parte em uso) |
| approvals → movements | CASCADE |

---

## 📈 ÍNDICES (Otimização)

Total de **35 índices** criados para:
- Buscas por email (users)
- Buscas por código (parts, equipment)
- Filtros por status
- Ordenação por data
- Queries de relatório

---

## 🚀 COMO USAR

### Opção 1: Executar o SQL diretamente
```bash
# PostgreSQL
psql -U usuario -d database -f CRIACAO_BANCO_DE_DADOS.sql

# SQLite
sqlite3 banco.db < CRIACAO_BANCO_DE_DADOS.sql
```

### Opção 2: Via Adonis (seu framework)
```bash
# As migrações já estão em backend/database/migrations/
node ace migration:run
```

### Opção 3: Via DBeaver ou similar
1. Abrir arquivo `CRIACAO_BANCO_DE_DADOS.sql`
2. Selecionar tudo (Ctrl+A)
3. Executar (Ctrl+Enter)

---

## ✅ VERIFICAÇÃO

Após criar o banco, executar:

```sql
-- Ver todas as tabelas
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public';

-- Contar registros
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM parts;

-- Ver estrutura de uma tabela
\d parts;  -- PostgreSQL
.schema parts;  -- SQLite
```

---

## 📚 ARQUIVOS CRIADOS

| Arquivo | Propósito |
|---------|-----------|
| `CRIACAO_BANCO_DE_DADOS.sql` | Script SQL completo e comentado |
| `GUIA_CRIACAO_BANCO_DE_DADOS.md` | Guia detalhado passo a passo |
| `EXEMPLOS_QUERIES_SQL.md` | 100+ queries práticas |
| `RESUMO_RAPIDO.md` | Este arquivo |

---

## 💡 DICAS IMPORTANTES

### ✅ Sempre fazer isso:
```sql
-- Backup antes de mudanças
CREATE TABLE backup_parts AS SELECT * FROM parts;

-- Usar transações para múltiplas operações
BEGIN;
  UPDATE parts SET current_stock = 100;
  INSERT INTO audit_logs ...;
COMMIT;
```

### ❌ Nunca fazer isso:
```sql
-- Sem WHERE (deleta tudo!)
DELETE FROM parts;

-- Sem backup
UPDATE users SET password = 'nova_senha';

-- Confiar apenas em soft delete
DELETE FROM users;  -- Melhor: UPDATE users SET deleted_at = NOW()
```

---

## 📞 SUPORTE

- **Documentação Schema:** [DATABASE_SCHEMA.md](./docs/DATABASE_SCHEMA.md)
- **Migrations:** [backend/database/migrations/](./backend/database/migrations/)
- **Modelos ORM:** [backend/app/models/](./backend/app/models/)

---

**Data de Criação:** 29 de maio de 2026  
**Sistema:** Almoxarifado PCM v1.0  
**Versão do Banco:** 1.0
