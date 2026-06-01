# 🔐 Garantia de Modularidade - Almoxarifado PCM

## 🎯 Objetivo
Garantir que **NENHUM módulo novo quebra outro** e que toda implementação é **100% reversível**.

---

## 📊 DIAGRAMA DE DEPENDÊNCIAS (Acíclico)

```
[AUTH] ← base
  ↓
[USERS] (lê AUTH)
  ↓
┌─────────────────────────────────────────────────────────┐
│                                                         │
├─ [PARTS]       (lê USERS via responsibleId)            │
│   ├─ [PART_IMAGES]    (lê PARTS, isolado)              │
│   └─ [QR_CODE]        (lê PARTS, isolado)              │
│                                                         │
├─ [EQUIPMENT]   (lê USERS, independente)                │
│   └─ [EQUIPMENT_CONSUMPTION] (lê EQUIPMENT, isolado)   │
│                                                         │
├─ [MOVEMENTS]   (lê PARTS, USERS, EQUIPMENT)            │
│   ├─ [APPROVAL]       (lê MOVEMENTS, existe)           │
│   ├─ [STOCK_ADJUSTMENT] (cria MOVEMENTS, isolado)      │
│   └─ [DASHBOARD_KPI]  (lê-apenas, isolado)             │
│                                                         │
├─ [PURCHASE_REQUISITION] (lê PARTS, novo + isolado)     │
│                                                         │
├─ [EXTERNAL_REPAIR]      (lê EQUIPMENT, novo + isolado) │
│                                                         │
└─ [REPORTS] (lê tudo, read-only, isolado)               │
    ├─ [STOCK_REPORT]        (isolado)
    ├─ [MOVEMENTS_REPORT]    (isolado)
    ├─ [CONSUMPTION_REPORT]  (isolado)
    ├─ [AUDIT_REPORT]        (isolado)
    └─ [DASHBOARD_REPORT]    (isolado)

[EMAIL_SERVICE] ← transversal (não quebra nada, apenas envia)
```

### 🔑 Regra de Ouro
**Se um módulo lê dados de outro (foreign key), ele está abaixo na hierarquia.**

- ✅ Novo módulo lê Equipment → ok
- ✅ Novo módulo cria Movement → ok
- ❌ Novo módulo modifica auth.ts → NÃO
- ❌ Novo módulo edita User model core → NÃO

---

## 🛡️ PADRÃO DE ISOLAMENTO

### Antes de Implementar Qualquer Coisa

```typescript
// ❌ ERRADO - acoplamento circular
// parts_service.ts
import { movementsService } from './movements_service'  // importa outro service!

// SEMPRE via API, nunca direto!
```

```typescript
// ✅ CORRETO - via API (desacoplado)
// parts_service.ts
class PartsService {
  async getPartWithMovementHistory(partId) {
    const part = await api.get(`/parts/${partId}`)
    const movements = await api.get(`/movements?partId=${partId}`)
    return { ...part, movements }
  }
}

// Cada um tem seu endpoint, ambos podem ser chamados independentemente
```

---

## 📝 CHECKLIST DE SEGURANÇA (Antes de Implementar)

### 1. ANTES DE CRIAR ARQUIVO

```
□ Entendo que não vou mexer em:
  □ auth.ts (config)
  □ auth_controller.ts (controller)
  □ auth_middleware.ts (middleware)
  □ user.ts model (apenas adicionar relacionamento se necessário)
  □ routes.ts structure (apenas ADICIONAR rotas, não mexer em grupos)

□ Novo arquivo será em folder existente ou novo folder ?
  □ Se novo, vai criar confusão? Melhor usar existing!
  
□ O novo modelo depende de outro modelo?
  □ Sim? Usar belongsTo/hasMany (Lucid relationships)
  □ Não criar property/coluna duplicada!
  
□ O novo controller faz chamada a outro controller?
  □ SIM? ❌ Errado! Refactor para usar Service separado
  □ NÃO? ✅ Correto!

□ Frontend: novo service importa outro service?
  □ SIM? ❌ Errado! Usar ApiService + passar dados entre screens
  □ NÃO? ✅ Correto!
```

---

## 🧪 TESTE DE REVERSIBILIDADE

Todo módulo deve passar neste teste:

```bash
# 1. Estou no main branch, tudo funciona
git status
# On branch main, working tree clean

# 2. Implementei módulo XXX (3-5 commits)
git log --oneline -5
# abc123 feat: add xxx endpoints
# def456 feat: add xxx model/migration
# ghi789 feat: add xxx frontend screen

# 3. Teste o módulo (deve funcionar)
npm run test -- xxx.test.ts   # backend tests
npm run test -- xxx_test.dart # frontend tests

# 4. REVERSÃO SEGURA (desfazendo tudo)
git revert -m 1 <oldest-commit-hash>
git revert -m 2 <...>

# 5. Verificar se sistema volta ao estado anterior
npm run test -- auth.test.ts      # ✅ deve passar
npm run test -- parts.test.ts     # ✅ deve passar
npm run test -- movements.test.ts # ✅ deve passar

# ⚠️ Se falhar neste teste, módulo não é modular o suficiente
```

---

## 🗄️ ESTRUTURA DE BANCO DE DADOS

### Regra: Foreign Keys Sempre Referenciam Tabelas Existentes

```sql
-- ✅ CORRETO
CREATE TABLE stock_adjustments (
  id VARCHAR(36) PRIMARY KEY,
  part_id VARCHAR(36) NOT NULL,
  requested_by_id VARCHAR(36) NOT NULL,
  FOREIGN KEY (part_id) REFERENCES parts(id),
  FOREIGN KEY (requested_by_id) REFERENCES users(id)
);

-- ❌ ERRADO - referencia tabela que não existe yet
CREATE TABLE my_weird_table (
  id VARCHAR(36) PRIMARY KEY,
  some_new_entity_id VARCHAR(36) NOT NULL,
  FOREIGN KEY (some_new_entity_id) REFERENCES new_entity(id)  -- não existe!
);
```

### Cascata de Delete (Segura)

```typescript
// Migration:
table.string('part_id')
  .references('parts.id')
  .onDelete('CASCADE')  // Se part deletar, ajuste também deleta

// Nunca usar RESTRICT se não está seguro dos efeitos!
```

---

## 🔄 CICLO SEGURO DE DESENVOLVIMENTO

```
FASE: Stock Adjustment (exemplo)
├─ 1. Criar migration (tabela depende de existing)
│   └─ Migration: create_stock_adjustments_table
│       └─ Validação: part_id FK existe? ✅
│
├─ 2. Criar model
│   └─ StockAdjustment model
│       ├─ belongsTo(Part) ✅
│       ├─ belongsTo(User) ✅
│       └─ hasOne(Movement)? ❌ Não, movements têm múltiplos itens
│
├─ 3. Criar controller
│   └─ StockAdjustmentsController
│       ├─ store() → cria ajuste (pending)
│       ├─ approve() → cria Movement + atualiza Part.currentStock
│       └─ Sem imports de MovementsController! ✅
│           (usa Models + Services, não Controllers)
│
├─ 4. Adicionar rotas (APENAS adicionar)
│   └─ router.resource('stock-adjustments', ...)
│       └─ ⚠️ NUNCA mexer em outros grupos!
│
├─ 5. Criar service frontend
│   └─ StockAdjustmentService
│       ├─ Não importa MovementsService ✅
│       ├─ Chama API endpoints direto ✅
│       └─ Dados da resposta são parseados localmente ✅
│
├─ 6. Criar screen
│   └─ StockAdjustmentScreen
│       ├─ Form para criar ajuste ✅
│       ├─ Lista de ajustes ✅
│       └─ Aprovação (admin) ✅
│
├─ 7. Testes (80%+ coverage)
│   ├─ backend/tests/stock_adjustment.test.ts ✅
│   └─ frontend/test/stock_adjustment_service_test.dart ✅
│
└─ 8. Commit
    └─ git commit -m "feat: add stock adjustment module"
        └─ Apenas ADD, não MODIFY arquivos core ✅
```

---

## 📌 LISTA DE ARQUIVOS INTOCÁVEIS

```
❌ NUNCA EDITAR
├─ backend/app/controllers/auth_controller.ts
├─ backend/app/models/user.ts (apenas adicionar relacionamento, não alterar)
├─ backend/config/auth.ts
├─ backend/config/database.ts
├─ backend/start/middleware.ts
├─ backend/package.json (apenas se absolutamente necessário)
├─ frontend/lib/main.dart
├─ frontend/lib/config/api_config.dart (estrutura, não URL)
├─ frontend/lib/services/service_locator.dart (adicionar registro, estrutura ok)
└─ docker-compose.yml (imagem, portas, versões)

⚠️ APENAS ADICIONAR (nunca remover/alterar existente)
├─ backend/start/routes.ts (router.resource(...) ✅, refatorar grupos ❌)
├─ frontend/lib/services/service_locator.dart (register novo ✅, remover ❌)
└─ backend/app/models/*.ts (adicionar relacionamento ✅, remover property ❌)

✅ LIVRE PARA CRIAR NOVO
├─ backend/app/controllers/xxx_controller.ts
├─ backend/app/models/xxx.ts
├─ backend/database/migrations/*_create_xxx_table.ts
├─ backend/app/services/xxx_service.ts
├─ frontend/lib/screens/xxx_screen.dart
├─ frontend/lib/services/xxx_service.dart
└─ Tests: backend/tests/xxx.test.ts, frontend/test/xxx_test.dart
```

---

## 🧩 PADRÃO DE SERVIÇO (Backend)

```typescript
// ✅ CORRETO - Serviço isolado
// backend/app/services/stock_adjustment_service.ts

import StockAdjustment from '#models/stock_adjustment'
import Part from '#models/part'
import Movement from '#models/movement'

class StockAdjustmentService {
  async approveAdjustment(adjustmentId: string, approverId: string) {
    const adjustment = await StockAdjustment.findOrFail(adjustmentId)
    
    // 1. Validar estado
    if (adjustment.status !== 'pending') {
      throw new Error('Ajuste não está pendente')
    }
    
    // 2. Buscar models relacionados (via relationships, não import de controllers)
    const part = await adjustment.related('part').load()
    
    // 3. Criar movement (via Model creation, não via MovementsController)
    const movement = await Movement.create({
      type: adjustment.correctQuantity > adjustment.currentQuantity ? 'AJUSTE_ADD' : 'AJUSTE_SUB',
      documentNumber: `ADJ-${adjustment.id}`,
      responsibleId: approverId,
      status: 'approved'
    })
    
    // 4. Atualizar part (direct update, não via PartsController)
    await part.merge({ currentStock: adjustment.correctQuantity }).save()
    
    // 5. Marcar como aprovado
    await adjustment.merge({
      status: 'approved',
      appliedAt: new Date()
    }).save()
    
    return adjustment
  }
}

// Usar no controller:
// backend/app/controllers/stock_adjustments_controller.ts
import { container } from '@adonisjs/core'

export default class StockAdjustmentsController {
  async approve({ params, response, auth }: HttpContext) {
    // ✅ Usar service, não outro controller
    const service = container.make(StockAdjustmentService)
    const approved = await service.approveAdjustment(params.id, auth.user!.id)
    
    return response.ok({ data: approved })
  }
}
```

---

## 🎨 PADRÃO DE SCREEN (Frontend)

```dart
// ✅ CORRETO - Screen isolado
// frontend/lib/screens/stock_adjustment_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/stock_adjustment_service.dart';
import '../services/service_locator.dart';

final stockAdjustmentProvider = StateNotifierProvider((ref) {
  final service = getIt<StockAdjustmentService>();
  return StockAdjustmentNotifier(service);
});

class StockAdjustmentScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adjustments = ref.watch(stockAdjustmentProvider);
    
    return Scaffold(
      appBar: AppBar(title: Text('Ajuste de Estoque')),
      body: ListView.builder(
        itemBuilder: (context, index) {
          return AdjustmentCard(adjustments[index]);
        }
      )
    );
  }
}

// ⚠️ NÃO FAZ:
// - import 'path/to/movements_screen.dart'  ❌ Acoplamento!
// - final data = getIt<MovementsService>()  ❌ Serviço diferente!
// - Navigator.push(MovementsScreen())       ❌ Dependência direta!

// ✅ PODE FAZER:
// - final adjustments = await service.getAdjustments()
// - setState() ou riverpod para atualizar local
// - Chamar API endpoint direto via service
```

---

## 🔍 TESTE RÁPIDO DE MODULARIDADE

Execute antes de abrir PR:

```bash
# 1. Backup atual
git stash create "before-modularity-test"

# 2. Remover últimos commits do módulo
git reset --hard HEAD~3  # ou quantos forem

# 3. Verificar se sistema ainda funciona
npm run test -- existing.test.ts  # ✅ deve passar

# 4. Restaurar mudanças
git stash pop

# 5. Verificar se novo módulo funciona
npm run test -- new_module.test.ts  # ✅ deve passar

# 6. Verificar se não quebrou existentes
npm run test -- existing.test.ts  # ✅ deve passar

# ⚠️ Se qualquer test falha, módulo não é modular!
```

---

## 📋 TEMPLATE DE TICKET GITHUB

```markdown
## Módulo: Stock Adjustment

### Objetivos
- [ ] Criar modelo StockAdjustment
- [ ] Controller com CRUD + approve
- [ ] Frontend screen com form
- [ ] Testes 80%+
- [ ] Sem quebra de funcionalidades existentes

### Dependências
- Requer: Parts, Users, Movements, Approval (já existem)
- Afeta: Nenhum módulo

### Estrutura de Arquivos
```bash
backend/
├── app/models/stock_adjustment.ts
├── app/controllers/stock_adjustments_controller.ts
├── database/migrations/*_create_stock_adjustments_table.ts
└── app/services/stock_adjustment_service.ts

frontend/
├── lib/screens/stock_adjustment_screen.dart
└── lib/services/stock_adjustment_service.dart
```

### Critério de Aceitar
- [x] Ajuste criado em estado pending
- [x] Aprovação cria Movement correto
- [x] Estoque atualizado
- [x] Histórico mantido
- [x] Testes passam
- [x] Sem erros ao reverter módulo anterior

### Notas
- Email ao aprovar (integração com EmailService)
- Não quebra nenhum workflow existente
- 100% reversível com git revert
```

---

## 🚨 SINAIS DE ALERTA

Se você vir isso, módulo NÃO é modular:

```
❌ "Precisei modificar auth_controller.ts"
   → Refactor para usar diferente, não modifique core

❌ "Criei 2 tabelas novas sem foreign keys claras"
   → Taças flutuantes, vai quebrar consistency

❌ "Meu service importa outro service"
   → Acoplamento circular, refactor para API calls

❌ "Tive que mexer em package.json"
   → Qual dependência? Precisa realmente?

❌ "Deletei coluna de uma tabela existente"
   → Backward incompatible, soft delete em vez disso!

❌ "Criei novo arquivo de routes"
   → Usa routes.ts existente, não cria novo!

❌ "Não consigo testar isoladamente"
   → Módulo não é suficientemente independente

✅ Todos os testes passam? Módulo pode ser revertido? Ninguém importa seu código?
   → MODULAR! 🎉
```

---

## 📞 CONTATO/DÚVIDAS

Se durante implementação surgir dúvida:

1. **Preciso modificar código existente?**
   - Sim: ❌ Pare, refactor design
   - Não: ✅ Continuar

2. **Meu módulo importa outro módulo?**
   - Via API (HttpClient): ✅ ok
   - Via import direto: ❌ Refactor

3. **Tenho 2 Controllers chamando um ao outro?**
   - Extrair lógica comum em Service: ✅ Solução
   - Deixar assim: ❌ Acoplamento

4. **Teste de reversão falha?**
   - Módulo tá muito acoplado
   - Revisar dependências
   - Refactor estrutura

---

## 🎉 CHECKLIST FINAL

Antes de fazer git push:

```
□ npm run test -- new_module.test.ts  ✅ passa
□ npm run test -- existing.test.ts    ✅ passa
□ Sem modificação em arquivos intocáveis
□ Novo código segue padrão AdonisJS/Flutter
□ Sem imports circulares
□ Git revert funciona sem erros
□ Documentação de API completa
□ Commit message clara e em inglês
□ Sem merge conflicts

PRONTO? 🚀 Faça PR!
```
