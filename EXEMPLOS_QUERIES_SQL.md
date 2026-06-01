# EXEMPLOS PRÁTICOS DE QUERIES SQL

## 🔍 CONSULTAS ÚTEIS PARA TRABALHAR COM O BANCO

---

## 1. USUÁRIOS

### Listar todos os usuários ativos
```sql
SELECT id, name, email, role, department, created_at 
FROM users 
WHERE is_active = true AND deleted_at IS NULL
ORDER BY name;
```

### Encontrar usuários por role
```sql
SELECT id, name, email, role 
FROM users 
WHERE role = 'admin' AND deleted_at IS NULL;
```

### Usuários com mais login recentes
```sql
SELECT u.name, s.created_at, s.ip_address 
FROM users u
JOIN sessions s ON u.id = s.user_id
ORDER BY s.created_at DESC 
LIMIT 10;
```

### Bloquear usuário após tentativas falhas
```sql
UPDATE users 
SET locked_until = NOW() + INTERVAL '1 hour',
    failed_attempts = 0
WHERE id = 'user-uuid' AND failed_attempts >= 5;
```

---

## 2. PEÇAS E CATEGORIAS

### Listar todas as peças com categorias
```sql
SELECT 
  p.id,
  p.code,
  p.name,
  c.name as category,
  p.current_stock,
  p.min_stock,
  p.max_stock,
  p.location,
  p.unit
FROM parts p
LEFT JOIN categories c ON p.category_id = c.id
WHERE p.deleted_at IS NULL
ORDER BY c.name, p.name;
```

### Peças com estoque baixo (CRÍTICO)
```sql
SELECT 
  code,
  name,
  current_stock,
  min_stock,
  ROUND((min_stock - current_stock), 2) as falta
FROM parts
WHERE current_stock < min_stock 
  AND deleted_at IS NULL
ORDER BY falta DESC;
```

### Peças com estoque em excesso
```sql
SELECT 
  code,
  name,
  current_stock,
  max_stock,
  ROUND((current_stock - max_stock), 2) as excesso
FROM parts
WHERE current_stock > max_stock 
  AND deleted_at IS NULL
ORDER BY excesso DESC;
```

### Peças por categoria
```sql
SELECT 
  c.name as categoria,
  COUNT(p.id) as total_pecas,
  SUM(p.current_stock) as estoque_total
FROM categories c
LEFT JOIN parts p ON c.id = p.category_id
WHERE p.deleted_at IS NULL
GROUP BY c.name
ORDER BY total_pecas DESC;
```

### Peça mais movimentada
```sql
SELECT 
  p.code,
  p.name,
  COUNT(mi.id) as total_movimentos,
  SUM(mi.quantity) as quantidade_total_movida
FROM parts p
JOIN movement_items mi ON p.id = mi.part_id
GROUP BY p.id, p.code, p.name
ORDER BY total_movimentos DESC
LIMIT 10;
```

---

## 3. MOVIMENTOS

### Todos os movimentos do mês atual
```sql
SELECT 
  m.id,
  m.type,
  m.document_number,
  u.name as responsavel,
  m.status,
  m.total_value,
  m.created_at
FROM movements m
JOIN users u ON m.responsible_id = u.id
WHERE EXTRACT(MONTH FROM m.created_at) = EXTRACT(MONTH FROM NOW())
  AND EXTRACT(YEAR FROM m.created_at) = EXTRACT(YEAR FROM NOW())
ORDER BY m.created_at DESC;
```

### Movimentos pendentes de aprovação
```sql
SELECT 
  m.id,
  m.type,
  m.document_number,
  u.name as responsavel,
  m.total_value,
  COUNT(a.id) as total_aprovadores,
  COUNT(CASE WHEN a.status = 'pending' THEN 1 END) as pendentes
FROM movements m
JOIN users u ON m.responsible_id = u.id
LEFT JOIN approvals a ON m.id = a.movement_id
WHERE m.status = 'pending'
GROUP BY m.id, m.type, m.document_number, u.name, m.total_value
ORDER BY m.created_at ASC;
```

### Total de entradas por fornecedor
```sql
SELECT 
  supplier,
  COUNT(id) as quantidade,
  SUM(total_value) as valor_total,
  MAX(created_at) as ultimo_movimento
FROM movements
WHERE type = 'ENTRADA' AND deleted_at IS NULL
GROUP BY supplier
ORDER BY valor_total DESC;
```

### Detalhes completos de um movimento
```sql
SELECT 
  m.id as movimento_id,
  m.type,
  m.document_number,
  m.nf_number,
  m.supplier,
  u.name as responsavel,
  p.code as codigo_peca,
  p.name as nome_peca,
  mi.quantity,
  mi.unit_price,
  mi.total_price,
  m.status
FROM movements m
JOIN users u ON m.responsible_id = u.id
JOIN movement_items mi ON m.id = mi.movement_id
JOIN parts p ON mi.part_id = p.id
WHERE m.id = 'COLOQUE-O-UUID-AQUI'
ORDER BY mi.created_at;
```

### Movimentos por período
```sql
SELECT 
  DATE_TRUNC('month', created_at) as periodo,
  type,
  COUNT(id) as quantidade,
  SUM(total_value) as valor_total
FROM movements
WHERE created_at >= '2025-01-01'
GROUP BY DATE_TRUNC('month', created_at), type
ORDER BY periodo DESC, type;
```

---

## 4. APROVAÇÕES

### Aprovações pendentes
```sql
SELECT 
  m.id as movimento_id,
  m.type,
  m.document_number,
  u.name as responsavel_movimento,
  a.id as aprovacao_id,
  ua.name as aprovador,
  a.created_at as data_criacao
FROM approvals a
JOIN movements m ON a.movement_id = m.id
JOIN users u ON m.responsible_id = u.id
JOIN users ua ON a.approver_id = ua.id
WHERE a.status = 'pending'
ORDER BY a.created_at ASC;
```

### Histórico de aprovações de um usuário
```sql
SELECT 
  m.type,
  m.document_number,
  a.status,
  a.comments,
  a.approved_at
FROM approvals a
JOIN movements m ON a.movement_id = m.id
WHERE a.approver_id = 'COLOQUE-O-UUID-DO-USUARIO'
ORDER BY a.created_at DESC;
```

### Aprovações por usuário (quem aprova mais)
```sql
SELECT 
  u.name,
  COUNT(a.id) as total_aprovacoes,
  COUNT(CASE WHEN a.status = 'approved' THEN 1 END) as aprovadas,
  COUNT(CASE WHEN a.status = 'rejected' THEN 1 END) as rejeitadas,
  COUNT(CASE WHEN a.status = 'pending' THEN 1 END) as pendentes
FROM approvals a
JOIN users u ON a.approver_id = u.id
GROUP BY u.id, u.name
ORDER BY total_aprovacoes DESC;
```

---

## 5. HISTÓRICO DE ESTOQUE

### Histórico de uma peça específica
```sql
SELECT 
  p.code,
  p.name,
  ph.old_stock,
  ph.new_stock,
  (ph.new_stock - ph.old_stock) as variacao,
  ph.change_type,
  m.type as tipo_movimento,
  ph.created_at
FROM part_history ph
JOIN parts p ON ph.part_id = p.id
LEFT JOIN movements m ON ph.movement_id = m.id
WHERE p.id = 'COLOQUE-O-UUID-DA-PECA'
ORDER BY ph.created_at DESC;
```

### Mudanças de estoque nos últimos 7 dias
```sql
SELECT 
  p.code,
  p.name,
  SUM(ph.new_stock - ph.old_stock) as variacao_total,
  COUNT(ph.id) as total_movimentos
FROM part_history ph
JOIN parts p ON ph.part_id = p.id
WHERE ph.created_at >= NOW() - INTERVAL '7 days'
GROUP BY p.id, p.code, p.name
ORDER BY variacao_total DESC;
```

### Detectar discrepâncias de estoque
```sql
SELECT 
  p.id,
  p.code,
  p.name,
  p.current_stock,
  ph.new_stock,
  ABS(p.current_stock - ph.new_stock) as discrepancia
FROM parts p
LEFT JOIN part_history ph ON p.id = ph.part_id
WHERE p.current_stock != ph.new_stock
ORDER BY discrepancia DESC;
```

---

## 6. AUDITORIA

### Últimas ações do sistema
```sql
SELECT 
  a.id,
  u.name as usuario,
  a.action,
  a.table_name,
  a.ip_address,
  a.created_at
FROM audit_logs a
LEFT JOIN users u ON a.user_id = u.id
ORDER BY a.created_at DESC
LIMIT 50;
```

### Ações de um usuário específico
```sql
SELECT 
  action,
  table_name,
  record_id,
  old_values,
  new_values,
  ip_address,
  created_at
FROM audit_logs
WHERE user_id = 'COLOQUE-O-UUID-DO-USUARIO'
ORDER BY created_at DESC;
```

### Mudanças em uma peça específica
```sql
SELECT 
  a.action,
  a.old_values,
  a.new_values,
  u.name as usuario,
  a.ip_address,
  a.created_at
FROM audit_logs a
LEFT JOIN users u ON a.user_id = u.id
WHERE a.table_name = 'parts' 
  AND a.record_id = 'COLOQUE-O-UUID-DA-PECA'
ORDER BY a.created_at DESC;
```

### Deletions (soft deletes)
```sql
SELECT 
  a.table_name,
  a.record_id,
  u.name as usuario_deletador,
  a.created_at as data_delecao,
  a.old_values
FROM audit_logs a
LEFT JOIN users u ON a.user_id = u.id
WHERE a.action = 'DELETE'
ORDER BY a.created_at DESC;
```

### Tentativas de acesso com falha
```sql
SELECT 
  email,
  failed_attempts,
  locked_until
FROM users
WHERE failed_attempts > 0
ORDER BY failed_attempts DESC;
```

---

## 7. RELATÓRIOS FINANCEIROS

### Valor total de movimentos por tipo
```sql
SELECT 
  type,
  COUNT(id) as quantidade,
  SUM(total_value) as valor_total,
  AVG(total_value) as valor_medio
FROM movements
WHERE created_at >= NOW() - INTERVAL '30 days'
GROUP BY type
ORDER BY valor_total DESC;
```

### Top 10 fornecedores por valor
```sql
SELECT 
  supplier,
  COUNT(id) as quantidade_pedidos,
  SUM(total_value) as valor_total,
  AVG(total_value) as valor_medio_pedido,
  MAX(created_at) as ultimo_pedido
FROM movements
WHERE type = 'ENTRADA' AND supplier IS NOT NULL
GROUP BY supplier
ORDER BY valor_total DESC
LIMIT 10;
```

### Peças com maior valor em estoque
```sql
SELECT 
  p.code,
  p.name,
  p.current_stock,
  mi.unit_price,
  (p.current_stock * mi.unit_price) as valor_estoque
FROM parts p
LEFT JOIN movement_items mi ON p.id = mi.part_id
WHERE p.deleted_at IS NULL
ORDER BY valor_estoque DESC
LIMIT 20;
```

### Custo médio de peças por categoria
```sql
SELECT 
  c.name,
  COUNT(DISTINCT p.id) as total_pecas,
  AVG(mi.unit_price) as preco_medio,
  MIN(mi.unit_price) as preco_minimo,
  MAX(mi.unit_price) as preco_maximo
FROM categories c
LEFT JOIN parts p ON c.id = p.category_id
LEFT JOIN movement_items mi ON p.id = mi.part_id
WHERE p.deleted_at IS NULL
GROUP BY c.id, c.name
ORDER BY preco_medio DESC;
```

---

## 8. DASHBOARDS

### Visão Geral do Sistema
```sql
SELECT 
  (SELECT COUNT(*) FROM users WHERE deleted_at IS NULL) as total_usuarios,
  (SELECT COUNT(*) FROM parts WHERE deleted_at IS NULL) as total_pecas,
  (SELECT COUNT(*) FROM categories) as total_categorias,
  (SELECT SUM(current_stock) FROM parts WHERE deleted_at IS NULL) as estoque_total,
  (SELECT COUNT(*) FROM movements WHERE status = 'pending') as movimentos_pendentes,
  (SELECT SUM(total_value) FROM movements WHERE created_at >= NOW() - INTERVAL '30 days') as valor_30_dias;
```

### Peças com maior rotatividade
```sql
SELECT 
  p.code,
  p.name,
  COUNT(ph.id) as total_movimentos,
  SUM(ABS(ph.new_stock - ph.old_stock)) as quantidade_movida,
  MAX(ph.created_at) as ultimo_movimento
FROM parts p
JOIN part_history ph ON p.id = ph.part_id
WHERE p.deleted_at IS NULL
GROUP BY p.id, p.code, p.name
ORDER BY total_movimentos DESC
LIMIT 15;
```

### Status geral de estoque
```sql
SELECT 
  'CRÍTICO' as status,
  COUNT(*) as quantidade,
  SUM(current_stock) as estoque_total
FROM parts 
WHERE current_stock < min_stock AND deleted_at IS NULL

UNION ALL

SELECT 
  'BAIXO',
  COUNT(*),
  SUM(current_stock)
FROM parts 
WHERE current_stock >= min_stock 
  AND current_stock < (min_stock * 1.5) 
  AND deleted_at IS NULL

UNION ALL

SELECT 
  'NORMAL',
  COUNT(*),
  SUM(current_stock)
FROM parts 
WHERE current_stock >= (min_stock * 1.5) 
  AND (max_stock IS NULL OR current_stock <= max_stock)
  AND deleted_at IS NULL

UNION ALL

SELECT 
  'EXCESSO',
  COUNT(*),
  SUM(current_stock)
FROM parts 
WHERE max_stock IS NOT NULL 
  AND current_stock > max_stock
  AND deleted_at IS NULL;
```

---

## 9. MANUTENÇÃO

### Verificar integridade de chaves estrangeiras
```sql
-- Peças órfãs (categoria deletada)
SELECT p.* FROM parts p
WHERE p.category_id IS NOT NULL 
  AND p.category_id NOT IN (SELECT id FROM categories);

-- Movement items órfãos
SELECT mi.* FROM movement_items mi
WHERE mi.movement_id NOT IN (SELECT id FROM movements)
   OR mi.part_id NOT IN (SELECT id FROM parts);
```

### Limpar dados antigos
```sql
-- Deletar soft deletes com mais de 1 ano
DELETE FROM users WHERE deleted_at < NOW() - INTERVAL '1 year';
DELETE FROM parts WHERE deleted_at < NOW() - INTERVAL '1 year';

-- Deletar sessões expiradas
DELETE FROM sessions WHERE expires_at < NOW();

-- Deletar refresh tokens expirados
DELETE FROM refresh_tokens WHERE expires_at < NOW();
```

### Estatísticas de tabelas
```sql
SELECT 
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as tamanho
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

---

## 10. UPDATES E DELETES COMUNS

### Atualizar estoque de uma peça
```sql
UPDATE parts 
SET current_stock = 100,
    updated_at = NOW()
WHERE id = 'COLOQUE-O-UUID';
```

### Ativar/Desativar peça
```sql
UPDATE parts 
SET is_active = false,
    updated_at = NOW()
WHERE id = 'COLOQUE-O-UUID';
```

### Deletar soft delete de uma peça
```sql
UPDATE parts 
SET deleted_at = NOW(),
    updated_at = NOW()
WHERE id = 'COLOQUE-O-UUID';
```

### Restaurar peça deletada
```sql
UPDATE parts 
SET deleted_at = NULL,
    updated_at = NOW()
WHERE id = 'COLOQUE-O-UUID';
```

### Cancelar movimento
```sql
UPDATE movements 
SET status = 'cancelled',
    updated_at = NOW()
WHERE id = 'COLOQUE-O-UUID';
```

---

**Dica:** Sempre faça backup antes de executar UPDATE ou DELETE!

```sql
-- Criar backup de uma tabela
CREATE TABLE parts_backup AS SELECT * FROM parts;
```
