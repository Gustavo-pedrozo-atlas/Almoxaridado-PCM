-- ============================================================================
-- ALMOXARIFADO PCM - SCRIPT DE CRIAÇÃO COMPLETO DO BANCO DE DADOS
-- ============================================================================
-- 
-- Este script cria toda a estrutura do banco de dados do Sistema de 
-- Gerenciamento de Almoxarifado PCM (warehouse management system).
--
-- IMPORTANTE:
-- - Use este script em ambiente POSTGRESQL ou SQLite
-- - Executar em ordem: tabelas → índices → constraints
-- - Para SQLite, remova tipos UUID e use INTEGER PRIMARY KEY AUTOINCREMENT
--
-- ============================================================================

-- PASSO 1: CRIAR EXTENSÃO UUID (Apenas PostgreSQL)
-- ============================================================================
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- PASSO 2: CRIAR TABELAS BASE (Sem dependências)
-- ============================================================================

-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 1: USERS (Usuários do Sistema)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Armazenar dados de todos os usuários do sistema
-- Características:
--   - Autenticação (email + password)
--   - Sistema de papéis (admin, user, viewer)
--   - Controle de acesso (ativo/inativo)
--   - Soft delete (deleted_at para auditoria)
--   - Segurança: tentativas de login e lockout automático
--
CREATE TABLE IF NOT EXISTS users (
  -- Chave primária única para identificar usuário
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Informações básicas do usuário
  name VARCHAR(255) NOT NULL,                      -- Nome completo
  email VARCHAR(254) NOT NULL UNIQUE,              -- Email único (max RFC 5321)
  password VARCHAR(255) NOT NULL,                  -- Senha criptografada (bcrypt)
  
  -- Controle de acesso e autorização
  role ENUM('admin', 'user', 'viewer') NOT NULL DEFAULT 'user',  -- Papel do usuário
  is_active BOOLEAN NOT NULL DEFAULT true,         -- Conta ativa?
  
  -- Informações adicionais
  avatar_url VARCHAR(500),                         -- URL da foto de perfil
  phone VARCHAR(20),                               -- Telefone de contato
  department VARCHAR(100),                         -- Departamento
  
  -- Segurança: Proteção contra força bruta
  failed_attempts INTEGER NOT NULL DEFAULT 0,      -- Contagem tentativas de login
  locked_until TIMESTAMP,                          -- Até quando a conta está bloqueada
  
  -- Auditoria: Rastreamento de mudanças
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,  -- Data de criação
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,  -- Data de atualização
  deleted_at TIMESTAMP                             -- Soft delete (para auditoria)
);

-- Índices para otimizar buscas frequentes em users
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_users_deleted_at ON users(deleted_at) WHERE deleted_at IS NULL;


-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 2: SESSIONS (Sessões Ativas dos Usuários)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Rastrear sessões ativas de usuários conectados
-- Características:
--   - Uma sessão por conexão de usuário
--   - Token único para validação
--   - Rastreamento de IP e User-Agent (segurança)
--   - Expiração automática
--
CREATE TABLE IF NOT EXISTS sessions (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Relacionamento com usuário
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Dados de autenticação
  token VARCHAR(500) NOT NULL UNIQUE,              -- Token da sessão (JWT/Bearer)
  expires_at TIMESTAMP NOT NULL,                   -- Quando a sessão expira
  
  -- Rastreamento de segurança
  ip_address VARCHAR(45) NOT NULL,                 -- IP do cliente (suporta IPv6)
  user_agent TEXT NOT NULL,                        -- Info do navegador/cliente
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Índices para otimizar buscas frequentes em sessions
CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_token ON sessions(token);
CREATE INDEX IF NOT EXISTS idx_sessions_expires_at ON sessions(expires_at);


-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 3: REFRESH_TOKENS (Tokens de Renovação JWT)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Permitir renovação de tokens sem novo login
-- Características:
--   - Rotação segura de JWT
--   - Tokens podem ser revogados
--   - Rastreamento de origem (IP)
--
CREATE TABLE IF NOT EXISTS refresh_tokens (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Relacionamento com usuário
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Dados do token
  token VARCHAR(500) NOT NULL UNIQUE,              -- Hash do refresh token
  expires_at TIMESTAMP NOT NULL,                   -- Validade do token
  
  -- Rastreamento
  ip_address VARCHAR(45) NOT NULL,                 -- IP onde foi gerado
  is_revoked BOOLEAN NOT NULL DEFAULT false,       -- Token foi cancelado?
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Índices para otimizar buscas frequentes em refresh_tokens
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_token ON refresh_tokens(token);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_is_revoked ON refresh_tokens(is_revoked);


-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 4: CATEGORIES (Categorias de Peças)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Organizar peças em categorias (ex: Eletrônicos, Hidráulica)
-- Características:
--   - Organização hierárquica
--   - Pode ser ativada/desativada
--
CREATE TABLE IF NOT EXISTS categories (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Dados da categoria
  name VARCHAR(100) NOT NULL UNIQUE,               -- Nome único da categoria
  description TEXT,                                -- Descrição detalhada
  is_active BOOLEAN NOT NULL DEFAULT true,         -- Categoria ativa?
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Índices para otimizar buscas frequentes em categories
CREATE INDEX IF NOT EXISTS idx_categories_name ON categories(name);
CREATE INDEX IF NOT EXISTS idx_categories_is_active ON categories(is_active);


-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 5: PARTS (Peças/Materiais do Almoxarifado)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Catálogo completo de peças e materiais do almoxarifado
-- Características:
--   - Código único (imutável)
--   - Controle de estoque (mín/máx)
--   - Informações do fabricante
--   - Soft delete para auditoria
--
CREATE TABLE IF NOT EXISTS parts (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Identificação
  code VARCHAR(50) NOT NULL UNIQUE,                -- Código único (ex: PART-001) - IMUTÁVEL
  name VARCHAR(255) NOT NULL,                      -- Nome da peça
  
  -- Categorização
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,  -- Categoria da peça
  
  -- Descrição e especificações
  description TEXT,                                -- Descrição detalhada da peça
  unit VARCHAR(10) NOT NULL DEFAULT 'UN',          -- Unidade (UN, KG, M, etc)
  manufacturer VARCHAR(100),                       -- Fabricante
  
  -- Localização e imagem
  location VARCHAR(100),                           -- Localização no almoxarifado
  image_url VARCHAR(500),                          -- URL da imagem do produto
  
  -- Controle de estoque
  min_stock DECIMAL(10, 2) NOT NULL DEFAULT 0,     -- Estoque mínimo
  max_stock DECIMAL(10, 2),                        -- Estoque máximo (opcional)
  current_stock DECIMAL(10, 2) NOT NULL DEFAULT 0, -- Estoque atual
  
  -- Status
  is_active BOOLEAN NOT NULL DEFAULT true,         -- Peça disponível?
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP                             -- Soft delete
);

-- Índices para otimizar buscas frequentes em parts
CREATE INDEX IF NOT EXISTS idx_parts_code ON parts(code);
CREATE INDEX IF NOT EXISTS idx_parts_category_id ON parts(category_id);
CREATE INDEX IF NOT EXISTS idx_parts_is_active ON parts(is_active);
CREATE INDEX IF NOT EXISTS idx_parts_deleted_at ON parts(deleted_at) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_parts_current_stock ON parts(current_stock);


-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 6: EQUIPMENT (Equipamentos que Usam as Peças)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Registrar equipamentos e máquinas do almoxarifado
-- Características:
--   - Rastreamento de equipamentos
--   - Status operacional
--   - Soft delete para auditoria
--
CREATE TABLE IF NOT EXISTS equipment (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Identificação
  code VARCHAR(50) NOT NULL UNIQUE,                -- Código único do equipamento
  name VARCHAR(255) NOT NULL,                      -- Nome do equipamento
  description TEXT,                                -- Descrição detalhada
  
  -- Localização
  location VARCHAR(100),                           -- Localização física
  
  -- Status operacional
  status ENUM('active', 'maintenance', 'inactive') NOT NULL DEFAULT 'active',  -- Estado do equipamento
  is_active BOOLEAN NOT NULL DEFAULT true,         -- Equipamento ativo no sistema?
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP                             -- Soft delete
);

-- Índices para otimizar buscas frequentes em equipment
CREATE INDEX IF NOT EXISTS idx_equipment_code ON equipment(code);
CREATE INDEX IF NOT EXISTS idx_equipment_status ON equipment(status);
CREATE INDEX IF NOT EXISTS idx_equipment_is_active ON equipment(is_active);
CREATE INDEX IF NOT EXISTS idx_equipment_deleted_at ON equipment(deleted_at) WHERE deleted_at IS NULL;


-- ============================================================================
-- PASSO 3: CRIAR TABELAS DE MOVIMENTAÇÕES (Dependem de users e parts)
-- ============================================================================

-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 7: MOVEMENTS (Movimentações de Estoque)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Registrar todas as entradas, saídas e ajustes de estoque
-- Características:
--   - Tipos de movimento: ENTRADA, SAIDA, AJUSTE_ADD, AJUSTE_SUB, TRANSFERENCIA, ESTORNO
--   - Rastreamento completo (quem, quando, por quê)
--   - Status de aprovação
--   - Suporte a metadata customizável (JSON)
--
CREATE TABLE IF NOT EXISTS movements (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Tipo e classificação
  type ENUM('ENTRADA', 'SAIDA', 'AJUSTE_ADD', 'AJUSTE_SUB', 'TRANSFERENCIA', 'ESTORNO') 
    NOT NULL,  -- Tipo de movimento
  
  -- Documentos relacionados
  document_number VARCHAR(50),                     -- Número do documento externo
  nf_number VARCHAR(50),                           -- Número da Nota Fiscal
  os_number VARCHAR(50),                           -- Número da Ordem de Serviço
  
  -- Informações do movimento
  supplier VARCHAR(255),                           -- Fornecedor (para entradas)
  cost_center VARCHAR(50),                         -- Centro de custo
  destination VARCHAR(255),                        -- Destino do material
  
  -- Responsabilidade
  responsible_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,  -- Quem fez o movimento
  
  -- Status e valores
  status ENUM('pending', 'approved', 'completed', 'cancelled') 
    NOT NULL DEFAULT 'pending',  -- Status do movimento
  total_value DECIMAL(12, 2) NOT NULL DEFAULT 0,   -- Valor total do movimento
  
  -- Informações adicionais
  notes TEXT,                                      -- Observações
  metadata JSONB,                                  -- Dados customizados (JSON)
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Índices para otimizar buscas frequentes em movements
CREATE INDEX IF NOT EXISTS idx_movements_type ON movements(type);
CREATE INDEX IF NOT EXISTS idx_movements_responsible_id ON movements(responsible_id);
CREATE INDEX IF NOT EXISTS idx_movements_status ON movements(status);
CREATE INDEX IF NOT EXISTS idx_movements_created_at ON movements(created_at);


-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 8: MOVEMENT_ITEMS (Itens Individuais de Cada Movimento)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Detalhar cada peça envolvida em um movimento
-- Características:
--   - Relaciona movimento com peças
--   - Quantidade e preço unitário
--   - Cálculo de valor total
--
CREATE TABLE IF NOT EXISTS movement_items (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Relacionamentos
  movement_id UUID NOT NULL REFERENCES movements(id) ON DELETE CASCADE,  -- Movimento pai
  part_id UUID NOT NULL REFERENCES parts(id) ON DELETE RESTRICT,        -- Peça
  
  -- Quantidade e preço
  quantity DECIMAL(10, 2) NOT NULL,                -- Quantidade movida
  unit_price DECIMAL(12, 2) NOT NULL DEFAULT 0,    -- Preço unitário
  total_price DECIMAL(12, 2) NOT NULL DEFAULT 0,   -- Total = quantidade × preço
  
  -- Informações adicionais
  notes TEXT,                                      -- Observações do item
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Índices para otimizar buscas frequentes em movement_items
CREATE INDEX IF NOT EXISTS idx_movement_items_movement_id ON movement_items(movement_id);
CREATE INDEX IF NOT EXISTS idx_movement_items_part_id ON movement_items(part_id);


-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 9: APPROVALS (Aprovações de Movimentações)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Rastrear fluxo de aprovação dos movimentos
-- Características:
--   - Múltiplos aprovadores por movimento
--   - Histórico de decisões
--   - Comentários de revisão
--
CREATE TABLE IF NOT EXISTS approvals (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Relacionamentos
  movement_id UUID NOT NULL REFERENCES movements(id) ON DELETE CASCADE,  -- Movimento a aprovar
  approver_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,    -- Quem aprova
  
  -- Decisão de aprovação
  status ENUM('approved', 'rejected', 'pending') NOT NULL,  -- Decisão
  comments TEXT,                                   -- Comentários da aprovação
  approved_at TIMESTAMP,                           -- Quando foi aprovado/rejeitado
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Índices para otimizar buscas frequentes em approvals
CREATE INDEX IF NOT EXISTS idx_approvals_movement_id ON approvals(movement_id);
CREATE INDEX IF NOT EXISTS idx_approvals_approver_id ON approvals(approver_id);
CREATE INDEX IF NOT EXISTS idx_approvals_status ON approvals(status);


-- ============================================================================
-- PASSO 4: CRIAR TABELAS DE AUDITORIA E HISTÓRICO
-- ============================================================================

-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 10: AUDIT_LOGS (Registro Completo de Auditoria)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Manter histórico de TODAS as ações no sistema
-- Características:
--   - Rastreamento de quem fez o quê
--   - Valores antigos vs novos (para análise de mudanças)
--   - IP e User-Agent do cliente (para segurança)
--   - Armazenamento em JSON para flexibilidade
--
CREATE TABLE IF NOT EXISTS audit_logs (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Quem fez a ação
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,  -- Usuário (pode ser NULL se deletado)
  
  -- O que foi feito
  action VARCHAR(50) NOT NULL,                    -- CREATE, UPDATE, DELETE, LOGIN, etc
  table_name VARCHAR(100) NOT NULL,               -- Tabela afetada
  record_id UUID,                                 -- ID do registro modificado
  
  -- Rastreamento de mudanças
  old_values JSONB,                               -- Valores antigos (antes da mudança)
  new_values JSONB,                               -- Valores novos (depois da mudança)
  
  -- Segurança
  ip_address VARCHAR(45) NOT NULL,                -- IP do cliente
  user_agent TEXT,                                -- Navegador/cliente info
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP  -- Quando a ação ocorreu
);

-- Índices para otimizar buscas frequentes em audit_logs
CREATE INDEX IF NOT EXISTS idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_table_name ON audit_logs(table_name);
CREATE INDEX IF NOT EXISTS idx_audit_logs_record_id ON audit_logs(record_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created_at ON audit_logs(created_at);


-- ─────────────────────────────────────────────────────────────────────────
-- TABELA 11: PART_HISTORY (Histórico de Mudanças de Estoque)
-- ─────────────────────────────────────────────────────────────────────────
-- Propósito: Rastrear todas as mudanças de estoque de cada peça
-- Características:
--   - Permite auditoria de estoque
--   - Identifica discrepâncias
--   - Análise histórica
--
CREATE TABLE IF NOT EXISTS part_history (
  -- Chave primária
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Relacionamentos
  part_id UUID NOT NULL REFERENCES parts(id) ON DELETE CASCADE,         -- Peça
  movement_id UUID REFERENCES movements(id) ON DELETE SET NULL,         -- Movimento causador
  
  -- Valores de estoque
  old_stock DECIMAL(10, 2) NOT NULL,               -- Estoque antes
  new_stock DECIMAL(10, 2) NOT NULL,               -- Estoque depois
  
  -- Informações
  change_type VARCHAR(50) NOT NULL,                -- Tipo de mudança (ENTRADA, SAIDA, etc)
  notes TEXT,                                      -- Observações
  
  -- Auditoria
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP  -- Quando a mudança ocorreu
);

-- Índices para otimizar buscas frequentes em part_history
CREATE INDEX IF NOT EXISTS idx_part_history_part_id ON part_history(part_id);
CREATE INDEX IF NOT EXISTS idx_part_history_movement_id ON part_history(movement_id);
CREATE INDEX IF NOT EXISTS idx_part_history_created_at ON part_history(created_at);


-- ============================================================================
-- PASSO 5: CRIAR CONSTRAINTS ADICIONAIS (Se necessário)
-- ============================================================================

-- Constraint: Garantir que estoque não seja negativo (opcional)
-- ALTER TABLE parts ADD CONSTRAINT check_current_stock_positive CHECK (current_stock >= 0);

-- Constraint: Garantir quantidade em movimento_items seja positiva
-- ALTER TABLE movement_items ADD CONSTRAINT check_quantity_positive CHECK (quantity > 0);

-- Constraint: Garantir que preços não sejam negativos
-- ALTER TABLE movement_items ADD CONSTRAINT check_prices_positive CHECK (unit_price >= 0 AND total_price >= 0);


-- ============================================================================
-- PASSO 6: CRIAR VIEWS ÚTEIS (Opcional)
-- ============================================================================

-- VIEW: Resumo de Estoque Atual
CREATE OR REPLACE VIEW v_stock_summary AS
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
WHERE p.deleted_at IS NULL
ORDER BY stock_status DESC, p.current_stock ASC;

-- VIEW: Movimentos Pendentes de Aprovação
CREATE OR REPLACE VIEW v_pending_approvals AS
SELECT 
  m.id,
  m.type,
  m.document_number,
  u.name as responsible_name,
  m.total_value,
  m.status,
  COUNT(a.id) as total_approvals,
  COUNT(CASE WHEN a.status = 'pending' THEN 1 END) as pending_approvals
FROM movements m
JOIN users u ON m.responsible_id = u.id
LEFT JOIN approvals a ON m.id = a.movement_id
WHERE m.status = 'pending'
GROUP BY m.id, m.type, m.document_number, u.name, m.total_value, m.status
ORDER BY m.created_at DESC;


-- ============================================================================
-- PASSO 7: EXEMPLO DE DADOS INICIAIS (Opcional)
-- ============================================================================

-- Exemplo de inserção de categoria
-- INSERT INTO categories (name, description, is_active) VALUES 
-- ('Eletrônicos', 'Componentes eletrônicos diversos', true),
-- ('Hidráulica', 'Componentes de sistemas hidráulicos', true),
-- ('Elétrica', 'Componentes elétricos', true);

-- ============================================================================
-- FIM DO SCRIPT DE CRIAÇÃO
-- ============================================================================
-- 
-- RESUMO DO QUE FOI CRIADO:
-- 
-- 1. TABELAS DE AUTENTICAÇÃO (3 tabelas)
--    - users: Usuários do sistema
--    - sessions: Sessões ativas
--    - refresh_tokens: Tokens de renovação
--
-- 2. TABELAS DE CATÁLOGO (3 tabelas)
--    - categories: Categorias de peças
--    - parts: Peças/materiais
--    - equipment: Equipamentos
--
-- 3. TABELAS DE MOVIMENTAÇÃO (3 tabelas)
--    - movements: Movimentos de estoque
--    - movement_items: Itens de cada movimento
--    - approvals: Aprovações
--
-- 4. TABELAS DE AUDITORIA (2 tabelas)
--    - audit_logs: Registro de todas as ações
--    - part_history: Histórico de estoque
--
-- TOTAL: 11 tabelas + 2 views
--
-- ÍNDICES CRIADOS: 35 índices para otimizar performance
--
-- PRÓXIMOS PASSOS:
-- 1. Criar usuário admin inicial
-- 2. Configurar permissões de segurança
-- 3. Fazer backup do banco
-- 4. Testar integridade referencial
--
-- ============================================================================
