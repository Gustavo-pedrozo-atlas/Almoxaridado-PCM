# 🎯 Almoxarifado PCM - Roadmap Detalhado Modular

## 📌 PRINCÍPIOS FUNDAMENTAIS

```
1. ZERO mudanças no código existente que já funciona
2. Cada módulo é 100% isolado e testável
3. Nenhum módulo pode quebrar outro
4. Estrutura AdonisJS/Flutter mantida intacta
5. Dependências sempre unidirecionais (A → B, nunca B → A)
6. Dados compartilhados via Models/API, nunca via imports de services
```

---

## 📊 MAPA DE MÓDULOS EXISTENTES vs NOVOS

### ✅ MÓDULOS EXISTENTES (Não Tocar)
```
[AUTH] → Autenticação JWT
   ├─ login
   ├─ refresh token
   ├─ logout
   └─ profile (me)

[USERS] → Gerenciamento de Usuários
   ├─ CRUD completo
   ├─ Roles: admin/user/viewer
   └─ Password update

[PARTS] → Peças/Materiais
   ├─ CRUD com código único
   ├─ Categorias
   ├─ Estoque (mín/máx/crítico)
   ├─ Search (code/name/category)
   └─ Histórico de alterações (PartHistory)

[MOVEMENTS] → Movimentações
   ├─ Tipos: ENTRADA/SAIDA/AJUSTE_ADD/AJUSTE_SUB/TRANSFERENCIA/ESTORNO
   ├─ MovementItems (itens da movimentação)
   ├─ Status: pending/approved/completed/cancelled
   ├─ Approval workflow
   ├─ Filtros (tipo, status, período, responsável)
   └─ Dashboard stats (movimento/período)

[EQUIPMENT] → Ativos (Model + Migration existem)
   ├─ Modelo criado
   ├─ Status: active/maintenance/inactive
   ├─ Falta: Controller + Routes + Frontend

[REPORTS] → Relatórios
   ├─ Stock report
   ├─ Movements report
   ├─ Consumption report
   ├─ Audit report
   └─ Dashboard report (já existe)

[AUDIT_LOG] → Auditoria (Model + Migration existem)
   ├─ Log automático de ações
   ├─ Falta: Integração nos controllers

[APPROVAL] → Workflow (Model + Migration existem)
   ├─ Aprovação de movimentações
   ├─ Status: pending/approved/rejected
   └─ Já integrado ao Movement
```

### 🆕 MÓDULOS NOVOS (A IMPLEMENTAR EM FASES)

```
FASE 1: Completar Existentes (Sem Riscos)
├─ [EQUIPMENT_API] → Equipment Controller + Routes + Frontend
├─ [PARTS_IMAGES] → Upload de múltiplas imagens para peças
└─ [DASHBOARD_KPI] → Dashboard com indicadores em tempo real

FASE 2: Dependências Simples (Isolados)
├─ [QR_CODE] → Geração e leitura de QR code
├─ [STOCK_ADJUSTMENT] → Ajuste de estoque com workflow
└─ [EMAIL_SERVICE] → Notificações automáticas (async)

FASE 3: Novos Módulos Independentes
├─ [PURCHASE_REQUISITION] → Requisição de compras
├─ [EXTERNAL_REPAIR] → Consertos externos (Kanban)
└─ [EQUIPMENT_CONSUMPTION] → Relatório de consumo por ativo

FASE 4: Melhorias Avançadas (Opcional)
├─ [ABC_ANALYSIS] → Curva ABC
├─ [REORDER_POINT] → Ponto de reposição + sugestão de compra
├─ [MTBF_MTTR] → Indicadores de confiabilidade
└─ [INTEGRATION_SAP] → Integração com SAP (placeholder)
```

---

## 🔧 FASE 1: COMPLETAR EXISTENTES
### Duração: 2 semanas | Risco: Baixo | Dependências: Nenhuma

### 1.1 - EQUIPMENT_API
**Objetivo:** Expor endpoints para Ativos (model + migration já existem)

#### Backend
```
File: backend/app/controllers/equipment_controller.ts (novo)
- index()     → GET  /equipments [paginated, filtros]
- show()      → GET  /equipments/:id
- store()     → POST /equipments [criar]
- update()    → PUT  /equipments/:id
- destroy()   → DELETE /equipments/:id
- byStatus()  → GET  /equipments/status/:status

Validações (Vine):
- name: required, min 3, max 100
- code: required, unique, max 50
- status: enum(active, maintenance, inactive)

Relacionamentos:
- Equipment hasMany Movements (via histórico de consumo)
- Equipment hasMany PartHistory (itens consumidos no ativo)
```

```
File: backend/start/routes.ts (adicionar grupo)
router.group(() => {
  router.resource('equipments', 'EquipmentsController')
  router.get('equipments/status/:status', 'EquipmentsController.byStatus')
})
```

#### Frontend
```
File: frontend/lib/services/equipment_service.dart (novo)
- getEquipments(page, filters)
- getEquipmentById(id)
- createEquipment(data)
- updateEquipment(id, data)
- deleteEquipment(id)
- getByStatus(status)
- getConsumptionHistory(id)

Registrar em service_locator.dart:
getIt.registerSingleton<EquipmentService>(
  EquipmentService(api: getIt<ApiService>())
);
```

```
File: frontend/lib/screens/equipment_screen.dart (novo)
- Listagem com filtros (status, search)
- Criar/Editar equipment
- Exibir histórico de consumo
- Indicadores visuais por status
```

#### Testes
```
backend/tests/equipment.test.ts
- CRUD operations
- Filtros funcionam
- Validações (unique code, enum status)
- Relacionamentos (consumo do ativo)

frontend/test/equipment_service_test.dart
- Mock de API
- Parsing de respostas
- Tratamento de erros
```

**Critério de Aceitar:**
- ✅ Equipamento cadastrado e listado
- ✅ Consumo por ativo exibido corretamente
- ✅ Sem erro de validação para dados inválidos
- ✅ Testes cobrindo 80%+

---

### 1.2 - PARTS_IMAGES
**Objetivo:** Permitir múltiplas imagens por peça

#### Backend
```
File: backend/app/models/part_image.ts (novo)
class PartImage {
  @column()
  declare id: string
  
  @column()
  declare partId: string
  
  @column()
  declare imageUrl: string
  
  @column()
  declare order: number  // ordenação de exibição
  
  @column()
  declare isMain: boolean  // imagem principal
  
  @belongsTo(() => Part)
  declare part: BelongsTo<typeof Part>
}

File: backend/app/models/part.ts (modificar apenas relacionamento)
// Adicionar antes de @hasMany(() => PartHistory)
@hasMany(() => PartImage)
declare images: HasMany<typeof PartImage>
```

```
File: backend/database/migrations/*_create_part_images_table.ts (nova)
schema.createTable('part_images', (table) => {
  table.string('id').primary()
  table.string('part_id').references('parts.id').onDelete('CASCADE')
  table.text('image_url').notNullable()
  table.integer('order').defaultTo(0)
  table.boolean('is_main').defaultTo(false)
  table.timestamps()
})
```

```
File: backend/app/controllers/parts_controller.ts (modificar store/update)
// Adicionar ao store():
const images = request.file('images[]')  // upload array
if (images) {
  for (const file of images) {
    const filename = `${cuid2()}.${file.extname}`
    await file.move(app.publicPath('uploads/parts'))
    await part.related('images').create({
      imageUrl: `/uploads/parts/${filename}`,
      isMain: images.indexOf(file) === 0  // primeira é principal
    })
  }
}
```

#### Frontend
```
File: frontend/lib/services/parts_service.dart (modificar)
// Adicionar método:
uploadPartImages(partId, imageFiles)
  → POST /parts/:id/images (multipart/form-data)

deletePartImage(partId, imageId)
  → DELETE /parts/:id/images/:imageId

setMainImage(partId, imageId)
  → PUT /parts/:id/images/:imageId/main
```

```
File: frontend/lib/screens/parts_screen.dart (modificar edit form)
- Image picker widget
- Gallery de imagens
- Arrastar para reordenar
- Botão "Definir como principal"
```

#### Testes
```
backend/tests/parts.test.ts
- Upload múltiplas imagens
- Ordenação funciona
- Delete imagem não deleta part

frontend/test/parts_service_test.dart
- Upload image array
- Delete image
- Set main image
```

**Critério de Aceitar:**
- ✅ Peça com 3+ imagens funciona
- ✅ Imagem principal exibida no list
- ✅ Delete individual não afeta outras

---

### 1.3 - DASHBOARD_KPI
**Objetivo:** KPIs em tempo real (leitura apenas, não quebra nada)

#### Backend
```
File: backend/app/services/dashboard_service.ts (novo)
class DashboardService {
  async getKPIs(filters: DashboardFilters) {
    // Tudo READ-ONLY, apenas consulta banco
    const entradas = await this.countMovements('ENTRADA', filters)
    const saidas = await this.countMovements('SAIDA', filters)
    const totalMovements = entradas + saidas
    const totalInStock = await this.getTotalStockValue()
    const itemsCount = await this.countParts()
    const assetsCount = await this.countEquipments()
    const criticalParts = await this.getCriticalStockParts()
    
    return {
      entradas, saidas, totalMovements,
      totalInStock, itemsCount, assetsCount,
      criticalParts, ...
    }
  }

  async getTrendData(period: 'day'|'week'|'month') {
    // Movimentações por período para gráficos
  }
}

Registrar em container (IoC):
app.container.bind('DashboardService', () => new DashboardService())
```

```
File: backend/app/controllers/reports_controller.ts (adicionar)
async dashboard({ request, response }: HttpContext) {
  const service = container.make('DashboardService')
  const filters = {
    startDate: request.input('startDate'),
    endDate: request.input('endDate'),
    sector: request.input('sector'),      // se implementado
    costCenter: request.input('costCenter'), // se implementado
    assetId: request.input('assetId')
  }
  
  const kpis = await service.getKPIs(filters)
  const trends = await service.getTrendData('month')
  
  return response.ok({ data: { kpis, trends } })
}

Route: GET /dashboard/kpis
```

#### Frontend
```
File: frontend/lib/screens/dashboard_screen.dart (melhorar)
- Cards com indicadores (número grande + label)
- Auto-refresh a cada 30s (não bloqueia UI)
- Filtros por período no topo
- Gráficos com fl_chart (entradas/saídas por dia)
- Tabela de itens críticos abaixo

State (Riverpod):
final dashboardProvider = FutureProvider((ref) async {
  final service = ref.watch(dashboardServiceProvider)
  return service.getKPIs(filters)
})
```

#### Testes
```
backend/tests/dashboard.test.ts
- KPI calculations corretos
- Filtros reduzem números
- Performance (índices de DB)

frontend/test/dashboard_screen_test.dart
- Cards renderizam
- Filtro atualiza dados
- Gráficos não quebram
```

**Critério de Aceitar:**
- ✅ Dashboard carrega em < 2s
- ✅ Números são corretos
- ✅ Gráficos renderizam sem erro

---

## 🆕 FASE 2: DEPENDÊNCIAS SIMPLES
### Duração: 2 semanas | Risco: Baixo-Médio | Dependências: Modules isolados

### 2.1 - QR_CODE
**Objetivo:** Gerar QR code único por peça (apenas leitura do código para identificação)

#### Backend
```
File: backend/app/services/qr_code_service.ts (novo)
import qrcode from 'qrcode'

class QrCodeService {
  async generateForPart(part: Part): Promise<string> {
    // Gera URL: /qr/validate?code=ABC123
    const data = `${app.config.get('app.url')}/qr/validate?code=${part.code}`
    const qrImage = await qrcode.toDataURL(data)
    return qrImage  // base64 ou arquivo
  }

  async generateForEquipment(equipment: Equipment): Promise<string> {
    // Mesmo padrão
  }
}

Registrar em container
```

```
File: backend/app/models/part.ts (adicionar coluna)
// Checar se migration foi criada
@column()
declare qrCodeUrl: string | null

Se não existir, criar migration:
backend/database/migrations/*_add_qr_to_parts.ts
schema.alterTable('parts', (table) => {
  table.text('qr_code_url').nullable()
})
```

```
File: backend/app/controllers/parts_controller.ts (modificar store/update)
async store() {
  // ... validação
  const part = await Part.create(data)
  
  // Gerar QR após criar
  const qrService = container.make('QrCodeService')
  const qrUrl = await qrService.generateForPart(part)
  await part.merge({ qrCodeUrl: qrUrl }).save()
  
  return response.created({ data: part })
}
```

```
File: backend/app/controllers/qr_controller.ts (novo)
async validate({ request, response }: HttpContext) {
  const code = request.input('code')
  
  const part = await Part.findBy('code', code)
  if (!part) return response.notFound({ message: 'Peça não encontrada' })
  
  return response.ok({
    data: {
      id: part.id,
      code: part.code,
      name: part.name,
      currentStock: part.currentStock,
      location: part.location
    }
  })
}

Route: GET /qr/validate?code=...
```

#### Frontend
```
File: frontend/lib/widgets/qr_code_widget.dart (novo)
// Exibir QR code em detalhe de peça
QrCodeWidget(
  data: part.qrCodeUrl,  // URL para ler
  size: 200
)

File: frontend/lib/screens/qr_scanner_screen.dart (novo)
// Tela de scan (opcional, pode usar camera)
// Chamar /qr/validate ao ler código
// Exibir resultado (peça encontrada ou erro)
```

#### Testes
```
backend/tests/qr.test.ts
- QR gerado ao criar peça
- /qr/validate retorna peça correta
- Código inválido retorna 404

frontend/test/qr_widget_test.dart
- Widget renderiza
- Scanner funciona (se implementado)
```

**Critério de Aceitar:**
- ✅ QR gerado automaticamente ao criar peça
- ✅ QR valida e retorna dados corretos
- ✅ QR único por código

---

### 2.2 - STOCK_ADJUSTMENT
**Objetivo:** Workflow de ajuste de estoque (usa Approval que já existe)

#### Backend
```
File: backend/app/models/stock_adjustment.ts (novo)
class StockAdjustment {
  @column()
  declare id: string
  
  @column()
  declare partId: string
  
  @column()
  declare currentQuantity: number  // quantidade no sistema
  
  @column()
  declare correctQuantity: number  // quantidade correta
  
  @column()
  declare reason: string  // "inventário", "dano", etc
  
  @column()
  declare requestedBy: string  // usuário que solicitou
  
  @column()
  declare approvalId: string | null
  
  @column()
  declare status: 'pending' | 'approved' | 'rejected'  // espelhando Approval
  
  @column()
  declare notes: string | null
  
  @column.dateTime()
  declare appliedAt: DateTime | null
  
  @belongsTo(() => Part)
  declare part: BelongsTo<typeof Part>
  
  @belongsTo(() => User, { foreignKey: 'requestedBy' })
  declare requester: BelongsTo<typeof User>
  
  @belongsTo(() => Approval)
  declare approval: BelongsTo<typeof Approval>
}
```

```
File: backend/database/migrations/*_create_stock_adjustments_table.ts (nova)
schema.createTable('stock_adjustments', (table) => {
  table.string('id').primary()
  table.string('part_id').references('parts.id').onDelete('CASCADE')
  table.integer('current_quantity').notNullable()
  table.integer('correct_quantity').notNullable()
  table.string('reason').notNullable()
  table.string('requested_by').references('users.id')
  table.string('approval_id').references('approvals.id').nullable()
  table.enum('status', ['pending', 'approved', 'rejected']).defaultTo('pending')
  table.text('notes').nullable()
  table.timestamp('applied_at').nullable()
  table.timestamps()
})
```

```
File: backend/app/controllers/stock_adjustments_controller.ts (novo)
async store({ request, response, auth }: HttpContext) {
  // 1. Validar dados
  const { partId, correctQuantity, reason, notes } = request.body()
  
  const part = await Part.findOrFail(partId)
  
  // 2. Criar ajuste (estado: pending)
  const adjustment = await StockAdjustment.create({
    partId,
    currentQuantity: part.currentStock,
    correctQuantity,
    reason,
    requestedBy: auth.user!.id,
    status: 'pending'
  })
  
  // 3. Enviar notificação para gestor
  // (implementar no 2.3 - EMAIL_SERVICE)
  
  return response.created({ data: adjustment })
}

async approve({ request, response, auth }: HttpContext) {
  // Apenas admin/gestor
  if (auth.user?.role !== 'admin') return response.forbidden()
  
  const { id } = request.params()
  const adjustment = await StockAdjustment.findOrFail(id)
  
  // 1. Marcar como aprovado
  await adjustment.merge({ status: 'approved' }).save()
  
  // 2. Criar movimento de ajuste (AJUSTE_ADD ou AJUSTE_SUB)
  const type = adjustment.correctQuantity > adjustment.currentQuantity 
    ? 'AJUSTE_ADD' 
    : 'AJUSTE_SUB'
  
  const movement = await Movement.create({
    type,
    documentNumber: `ADJ-${adjustment.id}`,
    responsibleId: auth.user!.id,
    destination: 'Ajuste de Estoque',
    status: 'approved',
    notes: adjustment.reason
  })
  
  // 3. Criar item de movimento
  const quantity = Math.abs(adjustment.correctQuantity - adjustment.currentQuantity)
  await movement.related('items').create({
    partId: adjustment.partId,
    quantity,
    unitPrice: 0  // ajuste não tem valor
  })
  
  // 4. Atualizar estoque da peça
  const newStock = adjustment.correctQuantity
  await adjustment.part.merge({ currentStock: newStock }).save()
  
  // 5. Marcar como aplicado
  await adjustment.merge({ appliedAt: DateTime.now() }).save()
  
  return response.ok({ data: adjustment })
}

Routes:
POST   /stock-adjustments              → store
GET    /stock-adjustments              → index
GET    /stock-adjustments/:id          → show
POST   /stock-adjustments/:id/approve  → approve (admin only)
DELETE /stock-adjustments/:id          → destroy (pending only)
```

#### Frontend
```
File: frontend/lib/screens/stock_adjustment_screen.dart (novo)
- Listar ajustes (filtros: status, período, parte)
- Criar ajuste:
  - Selecionar peça
  - Qty atual (ler-se do banco)
  - Qty correta (input)
  - Motivo (dropdown: inventário/dano/perda/outro)
  - Notas (textarea)
- Tela de aprovação (admin apenas):
  - Listar ajustes pendentes
  - Botão Aprovar/Rejeitar
  - Histórico de ajustes aplicados

File: frontend/lib/services/stock_adjustment_service.dart (novo)
- createAdjustment(data)
- getAdjustments(filters)
- getById(id)
- approve(id)
- reject(id)
```

#### Testes
```
backend/tests/stock_adjustment.test.ts
- Criação de ajuste marca como pending
- Aprovação cria movimento e atualiza estoque
- Estoque final é correto
- Apenas admin pode aprovar

frontend/test/stock_adjustment_screen_test.dart
- Form valida dados
- Ajuste enviado ao servidor
- Histórico atualiza
```

**Critério de Aceitar:**
- ✅ Ajuste criado em estado pending
- ✅ Aprovação cria movimento correto
- ✅ Estoque atualizado após aprovação
- ✅ Histórico de ajustes mantido

---

### 2.3 - EMAIL_SERVICE
**Objetivo:** Enviar notificações automáticas (não bloqueia fluxo)

#### Backend
```
File: backend/app/services/email_service.ts (novo)
import mail from '@adonisjs/mail/services/main'

class EmailService {
  async notifyStockAdjustmentRequest(adjustment: StockAdjustment, admins: User[]) {
    // Enviar e-mail para admins que ajuste foi solicitado
    for (const admin of admins) {
      await mail.send((message) => {
        message
          .to(admin.email)
          .subject(`[PCM] Ajuste de Estoque Solicitado: ${adjustment.part.name}`)
          .htmlView('emails/stock_adjustment_request', {
            adjustment,
            approvalUrl: `${app.config.get('app.url')}/adjustments/${adjustment.id}`
          })
      })
    }
  }

  async notifyPurchaseRequisition(requisition: PurchaseRequisition) {
    // Similar pattern
  }

  async notifyMovementApproved(movement: Movement) {
    // Notificar responsável
  }
}

Registrar em container:
app.container.bind('EmailService', () => new EmailService())

// Usar:
const emailService = container.make('EmailService')
await emailService.notifyStockAdjustmentRequest(adjustment, admins)
```

```
File: backend/resources/views/emails/stock_adjustment_request.edge
<h2>Ajuste de Estoque Solicitado</h2>
<p>Peça: {{ adjustment.part.name }}</p>
<p>Motivo: {{ adjustment.reason }}</p>
<p><a href="{{ approvalUrl }}">Revisar e Aprovar</a></p>
```

```
File: backend/config/mail.ts (verificar se existe)
// Configuração SMTP
export const mailConfig = {
  driver: 'smtp',
  host: env.get('SMTP_HOST'),
  port: env.get('SMTP_PORT'),
  auth: {
    user: env.get('SMTP_USER'),
    pass: env.get('SMTP_PASSWORD')
  }
}
```

#### Variáveis de Ambiente
```
.env (adicionar):
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=seu-email@gmail.com
SMTP_PASSWORD=sua-senha-app
```

#### Testes
```
backend/tests/email.test.ts
- E-mail enviado corretamente
- Template renderiza
- Erro de envio não quebra fluxo (try/catch)

Use Mailtrap ou similar para testes
```

**Critério de Aceitar:**
- ✅ E-mail enviado sem bloquear requisição
- ✅ Template renderiza corretamente
- ✅ Erro de e-mail não afeta BD

---

## 🔐 FASE 3: NOVOS MÓDULOS INDEPENDENTES
### Duração: 4 semanas | Risco: Médio | Dependências: Cada um é isolado

### 3.1 - PURCHASE_REQUISITION
**Objetivo:** Solicitar compra de materiais (novo módulo, não quebra nada)

#### Estrutura Modular
```
backend/
├── app/models/
│   └── purchase_requisition.ts         ← novo model
│   └── purchase_requisition_item.ts    ← novo model
├── app/controllers/
│   └── purchase_requisitions_controller.ts  ← novo controller
└── database/migrations/
    └── *_create_purchase_requisitions_table.ts   ← nova migration
    └── *_create_purchase_requisition_items_table.ts ← nova migration

frontend/
├── lib/screens/
│   └── purchase_requisition_screen.dart ← nova screen
├── lib/services/
│   └── purchase_requisition_service.dart ← novo service
```

#### Models
```
backend/app/models/purchase_requisition.ts:

class PurchaseRequisition {
  @column()
  declare id: string
  
  @column()
  declare number: string  // auto-gerado: REQ-2024-001
  
  @column()
  declare requestedById: string
  
  @column()
  declare approvedById: string | null
  
  @column()
  declare status: 'open' | 'pending_approval' | 'approved' | 'sent_to_sap' | 'purchased' | 'finished'
  
  @column()
  declare priority: 'low' | 'medium' | 'high' | 'urgent'
  
  @column()
  declare justification: string
  
  @column()
  declare totalValue: number
  
  @column()
  declare notes: string | null
  
  @column.dateTime()
  declare approvedAt: DateTime | null
  
  @column.dateTime()
  declare sentToSapAt: DateTime | null
  
  @column.dateTime()
  declare completedAt: DateTime | null
  
  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime
  
  @belongsTo(() => User, { foreignKey: 'requestedById' })
  declare requester: BelongsTo<typeof User>
  
  @belongsTo(() => User, { foreignKey: 'approvedById' })
  declare approver: BelongsTo<typeof User>
  
  @hasMany(() => PurchaseRequisitionItem)
  declare items: HasMany<typeof PurchaseRequisitionItem>
}

backend/app/models/purchase_requisition_item.ts:

class PurchaseRequisitionItem {
  @column()
  declare id: string
  
  @column()
  declare requisitionId: string
  
  @column()
  declare partId: string | null  // pode ser null se item não cadastrado
  
  @column()
  declare description: string  // descrição livre para itens não cadastrados
  
  @column()
  declare quantity: number
  
  @column()
  declare unitPrice: number | null  // preço sugerido
  
  @column()
  declare supplier: string | null
  
  @column()
  declare notes: string | null
  
  @belongsTo(() => PurchaseRequisition)
  declare requisition: BelongsTo<typeof PurchaseRequisition>
  
  @belongsTo(() => Part)
  declare part: BelongsTo<typeof Part>
}
```

#### Controller
```
backend/app/controllers/purchase_requisitions_controller.ts:

async index({ request, response, auth }: HttpContext) {
  const status = request.input('status')
  const priority = request.input('priority')
  const page = request.input('page', 1)
  
  let query = PurchaseRequisition.query()
    .preload('requester')
    .preload('approver')
    .preload('items', (q) => q.preload('part'))
  
  if (status) query.where('status', status)
  if (priority) query.where('priority', priority)
  
  if (auth.user?.role !== 'admin') {
    query.where('requestedById', auth.user!.id)
  }
  
  const requisitions = await query.orderBy('createdAt', 'desc').paginate(page)
  return response.ok({ data: requisitions })
}

async store({ request, response, auth }: HttpContext) {
  const { items, priority, justification, notes } = request.body()
  
  // Validar itens
  if (!items || items.length === 0) {
    return response.unprocessableEntity({ message: 'Mínimo 1 item' })
  }
  
  // Gerar número único
  const lastReq = await PurchaseRequisition.query()
    .orderBy('number', 'desc')
    .first()
  
  const number = `REQ-${new Date().getFullYear()}-${String(parseInt(lastReq?.number?.split('-')[2] || '0') + 1).padStart(3, '0')}`
  
  // Criar requisição
  const requisition = await PurchaseRequisition.create({
    number,
    requestedById: auth.user!.id,
    priority,
    justification,
    notes,
    status: 'pending_approval',  // inicia em espera de aprovação
    totalValue: items.reduce((sum, item) => sum + (item.quantity * (item.unitPrice || 0)), 0)
  })
  
  // Criar itens
  for (const item of items) {
    await requisition.related('items').create(item)
  }
  
  // Notificar admin (Email Service)
  // emailService.notifyPurchaseRequisition(requisition)
  
  return response.created({ data: requisition })
}

async approve({ request, response, auth }: HttpContext) {
  // Apenas admin pode aprovar
  if (auth.user?.role !== 'admin') {
    return response.forbidden()
  }
  
  const { id } = request.params()
  const requisition = await PurchaseRequisition.findOrFail(id)
  
  await requisition.merge({
    status: 'approved',
    approvedById: auth.user!.id,
    approvedAt: DateTime.now()
  }).save()
  
  return response.ok({ data: requisition })
}

async sendToSap({ request, response, auth }: HttpContext) {
  // Apenas admin (placeholder para SAP)
  if (auth.user?.role !== 'admin') {
    return response.forbidden()
  }
  
  const { id } = request.params()
  const requisition = await PurchaseRequisition.findOrFail(id)
  
  if (requisition.status !== 'approved') {
    return response.unprocessableEntity({ message: 'Só aprovadas podem ir para SAP' })
  }
  
  // Aqui entraria integração SAP real
  // Por enquanto, apenas marcar como enviado
  
  await requisition.merge({
    status: 'sent_to_sap',
    sentToSapAt: DateTime.now()
  }).save()
  
  return response.ok({ data: requisition })
}
```

#### Routes
```
backend/start/routes.ts (adicionar ao grupo protegido):

router.resource('purchase-requisitions', 'PurchaseRequisitionsController')
  .only(['index', 'show', 'store'])

router.post('purchase-requisitions/:id/approve', 'PurchaseRequisitionsController.approve')
router.post('purchase-requisitions/:id/send-to-sap', 'PurchaseRequisitionsController.sendToSap')
```

#### Frontend
```
frontend/lib/screens/purchase_requisition_screen.dart:
- Listar requisições com filtros
- Criar requisição (form multi-step)
  - Step 1: Básico (prioridade, justificativa)
  - Step 2: Adicionar itens (cadastrados + não cadastrados)
  - Step 3: Review e enviar
- Ver detalhe
- Tela de aprovação (admin)

frontend/lib/services/purchase_requisition_service.dart:
- getRequisitions(filters)
- getById(id)
- create(data)
- approve(id)
- sendToSap(id)
```

#### Migrations
```
backend/database/migrations/*_create_purchase_requisitions_table.ts:
schema.createTable('purchase_requisitions', (table) => {
  table.string('id').primary()
  table.string('number').unique()  // REQ-2024-001
  table.string('requested_by_id').references('users.id')
  table.string('approved_by_id').references('users.id').nullable()
  table.enum('status', ['open', 'pending_approval', 'approved', 'sent_to_sap', 'purchased', 'finished']).defaultTo('pending_approval')
  table.enum('priority', ['low', 'medium', 'high', 'urgent']).defaultTo('medium')
  table.text('justification').notNullable()
  table.decimal('total_value', 12, 2).defaultTo(0)
  table.text('notes').nullable()
  table.timestamp('approved_at').nullable()
  table.timestamp('sent_to_sap_at').nullable()
  table.timestamp('completed_at').nullable()
  table.timestamps()
})

backend/database/migrations/*_create_purchase_requisition_items_table.ts:
schema.createTable('purchase_requisition_items', (table) => {
  table.string('id').primary()
  table.string('requisition_id').references('purchase_requisitions.id').onDelete('CASCADE')
  table.string('part_id').references('parts.id').nullable()
  table.text('description').notNullable()  // descrição livre
  table.integer('quantity').notNullable()
  table.decimal('unit_price', 12, 2).nullable()
  table.string('supplier').nullable()
  table.text('notes').nullable()
  table.timestamps()
})
```

#### Testes
```
backend/tests/purchase_requisition.test.ts:
- Criar requisição com itens
- Número auto-gerado é único
- Apenas admin aprova
- Status transita corretamente

frontend/test/purchase_requisition_service_test.dart:
- Service faz chamadas corretas
- Dados parseiam
- Erros tratados
```

**Critério de Aceitar:**
- ✅ Requisição criada e listada
- ✅ Número único e auto-gerado
- ✅ Workflow de aprovação funciona
- ✅ Integração SAP é placeholder (não quebra se vazia)

---

### 3.2 - EXTERNAL_REPAIR (Consertos Externos)
**Objetivo:** Rastrear equipamentos em manutenção (Kanban workflow)

#### Estrutura Similar a Purchase Requisition
```
Models:
- ExternalRepair
- ExternalRepairDocument (para anexar NF, fotos, etc)

States (Kanban):
Solicitação → Remessa → Aguardando Coleta → Em Transporte 
→ Fornecedor → Em Conserto → Concluído → Retorno → Recebido → Finalizado

Controller: ExternalRepairsController
Routes: /external-repairs (CRUD + state transitions)

Frontend: 
- Kanban board interativo
- Criar conserto
- Arrastar entre colunas
- Anexar documentos
```

**[Implementação similar a Purchase Requisition, mas com Kanban board no frontend]**

---

### 3.3 - EQUIPMENT_CONSUMPTION
**Objetivo:** Relatório de consumo por ativo

#### Backend
```
File: backend/app/controllers/reports_controller.ts (adicionar método):

async consumptionByAsset({ request, response }: HttpContext) {
  const { assetId, startDate, endDate } = request.qs()
  
  const asset = await Equipment.findOrFail(assetId)
  
  const movements = await Movement.query()
    .whereIn('type', ['SAIDA', 'AJUSTE_SUB'])
    .whereHas('items')  // tem itens
    .whereBetween('createdAt', [startDate, endDate])
    .where('destination', asset.name)  // FIXME: melhorar com foreign key
    .preload('items', (q) => q.preload('part'))
  
  // Agregar por peça
  const consumption = {}
  movements.forEach(m => {
    m.items.forEach(item => {
      if (!consumption[item.part.id]) {
        consumption[item.part.id] = {
          part: item.part,
          totalQuantity: 0,
          totalValue: 0
        }
      }
      consumption[item.part.id].totalQuantity += item.quantity
      consumption[item.part.id].totalValue += item.quantity * (item.unitPrice || 0)
    })
  })
  
  return response.ok({
    data: {
      asset,
      consumption: Object.values(consumption),
      summary: {
        totalItems: Object.keys(consumption).length,
        totalQuantity: Object.values(consumption).reduce((sum, c) => sum + c.totalQuantity, 0),
        totalValue: Object.values(consumption).reduce((sum, c) => sum + c.totalValue, 0)
      }
    }
  })
}

Route: GET /reports/consumption/asset/:assetId?startDate=...&endDate=...
```

#### Frontend
```
File: frontend/lib/screens/equipment_consumption_report_screen.dart:
- Selecionar ativo
- Período (calendário)
- Gerar relatório
  - Tabela com itens consumidos
  - Gráficos de valor/quantidade
  - Exportar PDF/Excel
```

**Critério de Aceitar:**
- ✅ Relatório mostra consumo correto por ativo
- ✅ Período filtra corretamente
- ✅ Valores são exatos

---

## 📋 RESUMO DE FASES

| Fase | Módulo | Duração | Risco | Novo Code? | Quebra Algo? |
|------|--------|---------|-------|-----------|--------------|
| 1 | Equipment API | 1 sem | Baixo | 300 LOC | ❌ |
| 1 | Parts Images | 1 sem | Baixo | 200 LOC | ❌ |
| 1 | Dashboard KPI | 1 sem | Baixo | 400 LOC | ❌ |
| 2 | QR Code | 1 sem | Baixo | 250 LOC | ❌ |
| 2 | Stock Adjustment | 1 sem | Médio | 500 LOC | ❌ |
| 2 | Email Service | 3 dias | Médio | 150 LOC | ❌ |
| 3 | Purchase Requisition | 1.5 sem | Médio | 800 LOC | ❌ |
| 3 | External Repair | 1.5 sem | Médio | 800 LOC | ❌ |
| 3 | Equipment Consumption | 3 dias | Baixo | 200 LOC | ❌ |
| **TOTAL** | **9 módulos** | **~12 semanas** | - | ~4300 LOC | ❌ |

---

## 🛡️ CHECKLIST PARA CADA MÓDULO

```
□ Migration criada e migrada (node ace migration:run)
□ Model criado com relacionamentos
□ Controller com validações (Vine)
□ Rotas adicionadas a routes.ts
□ Frontend Service criado e registrado no ServiceLocator
□ Frontend Screen criado e responsivo
□ Testes backend cobrindo 80%+
□ Testes frontend mockando API
□ Documentação de API (JSON schema)
□ Sem imports circulares
□ Sem modificações em código existente
□ git commit com mensagem clara
```

---

## 🚀 PRÓXIMOS PASSOS

1. ✅ Ler este documento
2. ⏭️ Iniciar FASE 1 com Equipment API
3. ⏭️ Testar em localhost:3333
4. ⏭️ Commit: "feat: add equipment api"
5. ⏭️ Fazer PR no GitHub
6. ⏭️ Continuar com próximo módulo

---

## 📞 CHECAGEM DE SEGURANÇA

Nenhum módulo deve:
- ❌ Editar auth.ts, routes.ts structure, auth_middleware.ts
- ❌ Mudar Models existentes (apenas adicionar relacionamentos)
- ❌ Quebrar rotas existentes
- ❌ Alterar package.json sem necessidade
- ❌ Criar novos arquivos de config (usar config/ existente)

Todos devem:
- ✅ Usar auth middleware
- ✅ Validar entrada com Vine
- ✅ Ter testes
- ✅ Seguir padrão AdonisJS/Flutter
- ✅ Ser completamente isolados
