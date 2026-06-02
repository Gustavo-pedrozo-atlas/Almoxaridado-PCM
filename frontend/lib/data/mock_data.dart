/// Dados mockados para o modo WEB_PREVIEW
/// 
/// Estes dados permitem visualizar o sistema sem backend real.
/// São usados apenas para desenvolvimento visual e testes de UI.
library;

class MockData {
  // ==================== USUÁRIOS ====================
  static const Map<String, dynamic> adminUser = {
    'id': '1',
    'name': 'André Silva',
    'email': 'admin@pcm.com.br',
    'role': 'admin',
    'avatar_url': null,
    'isActive': true,
    'createdAt': '2024-01-15T10:00:00Z',
  };

  static const Map<String, dynamic> regularUser = {
    'id': '2',
    'name': 'João Santos',
    'email': 'joao@pcm.com.br',
    'role': 'user',
    'avatar_url': null,
    'isActive': true,
    'createdAt': '2024-02-20T14:30:00Z',
  };

  static List<Map<String, dynamic>> get allUsers => [
    adminUser,
    regularUser,
    {
      'id': '3',
      'name': 'Maria Oliveira',
      'email': 'maria@pcm.com.br',
      'role': 'user',
      'avatar_url': null,
      'isActive': true,
      'createdAt': '2024-03-10T09:15:00Z',
    },
    {
      'id': '4',
      'name': 'Carlos Pereira',
      'email': 'carlos@pcm.com.br',
      'role': 'viewer',
      'avatar_url': null,
      'isActive': false,
      'createdAt': '2024-04-05T16:45:00Z',
    },
  ];

  // ==================== CATEGORIAS ====================
  static List<Map<String, dynamic>> get categories => [
    {'id': '1', 'name': 'Elétrica', 'description': 'Materiais elétricos em geral', 'active': true},
    {'id': '2', 'name': 'Mecânica', 'description': 'Peças mecânicas e componentes', 'active': true},
    {'id': '3', 'name': 'Hidráulica', 'description': 'Sistemas e peças hidráulicas', 'active': true},
    {'id': '4', 'name': 'Pneumática', 'description': 'Componentes pneumáticos', 'active': true},
    {'id': '5', 'name': 'Instrumentação', 'description': 'Sensores e instrumentos de medição', 'active': true},
    {'id': '6', 'name': 'Consumíveis', 'description': 'Materiais de consumo geral', 'active': true},
  ];

  // ==================== PEÇAS ====================
  static List<Map<String, dynamic>> get parts => [
    {
      'id': '1',
      'name': 'Cabo Elétrico 10mm',
      'description': 'Cabo de cobre isolado 10mm²',
      'category_id': '1',
      'category_name': 'Elétrica',
      'sku': 'CAB-010',
      'current_stock': 150,
      'min_stock': 50,
      'max_stock': 500,
      'unit': 'metros',
      'price': 8.50,
      'location': 'A-12',
      'active': true,
    },
    {
      'id': '2',
      'name': 'Disjuntor 20A',
      'description': 'Disjuntor unipolar 20 Amperes',
      'category_id': '1',
      'category_name': 'Elétrica',
      'sku': 'DIS-020',
      'current_stock': 45,
      'min_stock': 20,
      'max_stock': 100,
      'unit': 'unidade',
      'price': 25.90,
      'location': 'A-14',
      'active': true,
    },
    {
      'id': '3',
      'name': 'Rolamento 6205',
      'description': 'Rolamento de esferas 6205 2RS',
      'category_id': '2',
      'category_name': 'Mecânica',
      'sku': 'ROL-6205',
      'current_stock': 8,
      'min_stock': 15,
      'max_stock': 50,
      'unit': 'unidade',
      'price': 18.75,
      'location': 'B-08',
      'active': true,
    },
    {
      'id': '4',
      'name': 'Mangueira Hidráulica 1/2"',
      'description': 'Mangueira hidráulica reforçada 1/2 polegada',
      'category_id': '3',
      'category_name': 'Hidráulica',
      'sku': 'MAN-050',
      'current_stock': 3,
      'min_stock': 10,
      'max_stock': 30,
      'unit': 'metros',
      'price': 32.00,
      'location': 'C-05',
      'active': true,
    },
    {
      'id': '5',
      'name': 'Sensor PT100',
      'description': 'Sensor de temperatura PT100',
      'category_id': '5',
      'category_name': 'Instrumentação',
      'sku': 'SEN-PT100',
      'current_stock': 25,
      'min_stock': 10,
      'max_stock': 40,
      'unit': 'unidade',
      'price': 145.00,
      'location': 'D-03',
      'active': true,
    },
    {
      'id': '6',
      'name': 'Luva de Proteção',
      'description': 'Luva de raspa para solda',
      'category_id': '6',
      'category_name': 'Consumíveis',
      'sku': 'LUV-RAS',
      'current_stock': 120,
      'min_stock': 50,
      'max_stock': 200,
      'unit': 'par',
      'price': 12.50,
      'location': 'E-01',
      'active': true,
    },
  ];

  // ==================== MOVIMENTAÇÕES ====================
  static List<Map<String, dynamic>> get movements => [
    {
      'id': '1',
      'type': 'entrada',
      'part_id': '1',
      'part_name': 'Cabo Elétrico 10mm',
      'quantity': 100,
      'unit': 'metros',
      'user_id': '1',
      'user_name': 'André Silva',
      'reason': 'Compra - Fornecedor Silva',
      'status': 'approved',
      'approved_by': '1',
      'approved_at': '2024-06-01T10:30:00Z',
      'created_at': '2024-06-01T09:15:00Z',
    },
    {
      'id': '2',
      'type': 'saida',
      'part_id': '2',
      'part_name': 'Disjuntor 20A',
      'quantity': 5,
      'unit': 'unidade',
      'user_id': '2',
      'user_name': 'João Santos',
      'reason': 'Manutenção Quadro Elétrico',
      'status': 'approved',
      'approved_by': '1',
      'approved_at': '2024-06-01T14:00:00Z',
      'created_at': '2024-06-01T13:45:00Z',
    },
    {
      'id': '3',
      'type': 'saida',
      'part_id': '3',
      'part_name': 'Rolamento 6205',
      'quantity': 2,
      'unit': 'unidade',
      'user_id': '2',
      'user_name': 'João Santos',
      'reason': 'Reparo Motor Elétrico',
      'status': 'pending',
      'approved_by': null,
      'approved_at': null,
      'created_at': '2024-06-02T08:30:00Z',
    },
    {
      'id': '4',
      'type': 'entrada',
      'part_id': '5',
      'part_name': 'Sensor PT100',
      'quantity': 10,
      'unit': 'unidade',
      'user_id': '1',
      'user_name': 'André Silva',
      'reason': 'Compra - Fornecedor Instrumental',
      'status': 'approved',
      'approved_by': '1',
      'approved_at': '2024-06-02T09:00:00Z',
      'created_at': '2024-06-02T08:45:00Z',
    },
  ];

  // ==================== DASHBOARD STATS ====================
  static Map<String, dynamic> get dashboardStats => {
    'total_parts': 1234,
    'critical_stock': 23,
    'movements_today': 45,
    'active_users': 12,
    'total_value': 285000.00,
    'low_stock_items': 15,
    'out_of_stock_items': 3,
    'pending_approvals': 7,
  };

  // ==================== RELATÓRIOS ====================
  static Map<String, dynamic> get stockReport => {
    'total_items': parts.length,
    'total_value': 285000.00,
    'critical_items': 2,
    'low_stock_items': 3,
    'out_of_stock_items': 0,
    'categories': categories.length,
  };

  static Map<String, dynamic> get movementsReport => {
    'total_movements': movements.length,
    'total_entries': movements.where((m) => m['type'] == 'entrada').length,
    'total_exits': movements.where((m) => m['type'] == 'saida').length,
    'pending_approvals': movements.where((m) => m['status'] == 'pending').length,
    'approved_today': movements.where((m) => m['status'] == 'approved').length,
  };
}