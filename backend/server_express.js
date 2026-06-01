import express from 'express';
import jwt from 'jsonwebtoken';
import bcrypt from 'bcrypt';
import cors from 'cors';
import { Pool } from 'pg';

const app = express();
const PORT = process.env.PORT || 3333;

// Configuração do banco de dados
const pool = new Pool({
  host: 'localhost',
  port: 5432,
  database: 'almoxarifado_pcm',
  user: 'postgres',
  password: '@Atlas123',
});

// Middleware
app.use(cors());
app.use(express.json());

// JWT Secret
const JWT_SECRET = process.env.JWT_SECRET || 'your-super-secret-jwt-key-change-in-production';

// Middleware de autenticação
const authenticate = (req, res, next) => {
  const authHeader = req.headers.authorization;
  
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ message: 'Token não fornecido' });
  }
  
  const token = authHeader.split(' ')[1];
  
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(401).json({ message: 'Token inválido' });
  }
};

// Middleware de autorização (admin)
const requireAdmin = (req, res, next) => {
  if (req.user.role !== 'admin') {
    return res.status(403).json({ message: 'Acesso negado' });
  }
  next();
};

// ==================== AUTH ====================

app.post('/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    
    const result = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
    
    if (result.rows.length === 0) {
      return res.status(401).json({ message: 'Credenciais inválidas' });
    }
    
    const user = result.rows[0];
    
    // Verificar senha
    const validPassword = await bcrypt.compare(password, user.password);
    if (!validPassword) {
      return res.status(401).json({ message: 'Credenciais inválidas' });
    }
    
    // Gerar tokens
    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: '15m' }
    );
    
    const refreshToken = jwt.sign(
      { id: user.id },
      JWT_SECRET,
      { expiresIn: '7d' }
    );
    
    res.json({
      token,
      refreshToken,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.post('/auth/refresh', async (req, res) => {
  try {
    const { refreshToken } = req.body;
    
    if (!refreshToken) {
      return res.status(401).json({ message: 'Refresh token necessário' });
    }
    
    const decoded = jwt.verify(refreshToken, JWT_SECRET);
    
    const result = await pool.query('SELECT * FROM users WHERE id = $1', [decoded.id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Usuário não encontrado' });
    }
    
    const user = result.rows[0];
    
    const newToken = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: '15m' }
    );
    
    res.json({ token: newToken, refreshToken });
  } catch (error) {
    res.status(401).json({ message: 'Refresh token inválido' });
  }
});

app.get('/auth/me', authenticate, async (req, res) => {
  try {
    const result = await pool.query('SELECT id, name, email, role FROM users WHERE id = $1', [req.user.id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Usuário não encontrado' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Profile error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.post('/auth/logout', authenticate, (req, res) => {
  res.json({ message: 'Logout realizado com sucesso' });
});

// ==================== PARTS ====================

app.get('/parts', authenticate, async (req, res) => {
  try {
    const { search, category_id, critical_only, minimum_only } = req.query;
    
    let query = `
      SELECT p.*, c.name as "categoryName" 
      FROM parts p 
      LEFT JOIN categories c ON p.category_id = c.id 
      WHERE 1=1
    `;
    const params = [];
    let paramIndex = 1;
    
    if (search) {
      query += ` AND (p.name ILIKE $${paramIndex} OR p.description ILIKE $${paramIndex})`;
      params.push(`%${search}%`);
      paramIndex++;
    }
    
    if (category_id) {
      query += ` AND p.category_id = $${paramIndex}`;
      params.push(category_id);
      paramIndex++;
    }
    
    if (critical_only === 'true') {
      query += ` AND p.quantity <= p.min_stock`;
    } else if (minimum_only === 'true') {
      query += ` AND p.quantity <= p.min_stock * 2 AND p.quantity > p.min_stock`;
    }
    
    query += ' ORDER BY p.name';
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Parts error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.get('/parts/:id', authenticate, async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT p.*, c.name as "categoryName" FROM parts p LEFT JOIN categories c ON p.category_id = c.id WHERE p.id = $1',
      [req.params.id]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Peça não encontrada' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Part error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.post('/parts', authenticate, requireAdmin, async (req, res) => {
  try {
    const { name, description, quantity, min_stock, location, category_id } = req.body;
    
    const result = await pool.query(
      `INSERT INTO parts (name, description, quantity, min_stock, location, category_id) 
       VALUES ($1, $2, $3, $4, $5, $6) RETURNING *`,
      [name, description || null, quantity || 0, min_stock || 10, location || null, category_id || null]
    );
    
    res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('Create part error:', error);
    res.status(500).json({ message: 'Erro ao criar peça' });
  }
});

app.put('/parts/:id', authenticate, requireAdmin, async (req, res) => {
  try {
    const { name, description, quantity, min_stock, location, category_id } = req.body;
    
    const result = await pool.query(
      `UPDATE parts SET name = $1, description = $2, quantity = $3, min_stock = $4, location = $5, category_id = $6 
       WHERE id = $7 RETURNING *`,
      [name, description, quantity, min_stock, location, category_id, req.params.id]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Peça não encontrada' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Update part error:', error);
    res.status(500).json({ message: 'Erro ao atualizar peça' });
  }
});

app.delete('/parts/:id', authenticate, requireAdmin, async (req, res) => {
  try {
    const result = await pool.query('DELETE FROM parts WHERE id = $1 RETURNING *', [req.params.id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Peça não encontrada' });
    }
    
    res.json({ message: 'Peça excluída com sucesso' });
  } catch (error) {
    console.error('Delete part error:', error);
    res.status(500).json({ message: 'Erro ao excluir peça' });
  }
});

app.get('/parts/stock/critical', authenticate, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT p.*, c.name as "categoryName" FROM parts p 
       LEFT JOIN categories c ON p.category_id = c.id 
       WHERE p.quantity <= p.min_stock 
       ORDER BY p.quantity ASC`
    );
    res.json(result.rows);
  } catch (error) {
    console.error('Critical stock error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.get('/parts/stock/minimum', authenticate, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT p.*, c.name as "categoryName" FROM parts p 
       LEFT JOIN categories c ON p.category_id = c.id 
       WHERE p.quantity <= p.min_stock * 2 AND p.quantity > p.min_stock 
       ORDER BY p.quantity ASC`
    );
    res.json(result.rows);
  } catch (error) {
    console.error('Minimum stock error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

// ==================== MOVEMENTS ====================

app.get('/movements', authenticate, async (req, res) => {
  try {
    const { type, status, start_date, end_date } = req.query;
    
    let query = `
      SELECT m.*, p.name as "partName", u.name as "userName"
      FROM movements m 
      LEFT JOIN parts p ON m.part_id = p.id 
      LEFT JOIN users u ON m.user_id = u.id 
      WHERE 1=1
    `;
    const params = [];
    let paramIndex = 1;
    
    if (type) {
      query += ` AND m.type = $${paramIndex}`;
      params.push(type);
      paramIndex++;
    }
    
    if (status) {
      query += ` AND m.status = $${paramIndex}`;
      params.push(status);
      paramIndex++;
    }
    
    if (start_date) {
      query += ` AND m.created_at >= $${paramIndex}`;
      params.push(start_date);
      paramIndex++;
    }
    
    if (end_date) {
      query += ` AND m.created_at <= $${paramIndex}`;
      params.push(end_date);
      paramIndex++;
    }
    
    query += ' ORDER BY m.created_at DESC LIMIT 100';
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Movements error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.get('/movements/:id', authenticate, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT m.*, p.name as "partName", u.name as "userName"
       FROM movements m 
       LEFT JOIN parts p ON m.part_id = p.id 
       LEFT JOIN users u ON m.user_id = u.id 
       WHERE m.id = $1`,
      [req.params.id]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Movimentação não encontrada' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Movement error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.post('/movements', authenticate, async (req, res) => {
  try {
    const { type, part_id, quantity, reason, status = 'pending' } = req.body;
    
    const result = await pool.query(
      `INSERT INTO movements (type, part_id, quantity, reason, status, user_id) 
       VALUES ($1, $2, $3, $4, $5, $6) RETURNING *`,
      [type, part_id, quantity, reason || null, status, req.user.id]
    );
    
    res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('Create movement error:', error);
    res.status(500).json({ message: 'Erro ao criar movimentação' });
  }
});

app.post('/movements/:id/approve', authenticate, requireAdmin, async (req, res) => {
  try {
    const { comments } = req.body;
    
    // Get movement
    const movementResult = await pool.query('SELECT * FROM movements WHERE id = $1', [req.params.id]);
    
    if (movementResult.rows.length === 0) {
      return res.status(404).json({ message: 'Movimentação não encontrada' });
    }
    
    const movement = movementResult.rows[0];
    
    if (movement.status !== 'pending') {
      return res.status(400).json({ message: 'Movimentação não está pendente' });
    }
    
    // Update movement status
    await pool.query('UPDATE movements SET status = $1, approved_at = NOW() WHERE id = $2', ['approved', req.params.id]);
    
    // Update part quantity
    if (movement.type === 'entrada') {
      await pool.query('UPDATE parts SET quantity = quantity + $1 WHERE id = $2', [movement.quantity, movement.part_id]);
    } else {
      await pool.query('UPDATE parts SET quantity = quantity - $1 WHERE id = $2', [movement.quantity, movement.part_id]);
    }
    
    res.json({ message: 'Movimentação aprovada com sucesso' });
  } catch (error) {
    console.error('Approve movement error:', error);
    res.status(500).json({ message: 'Erro ao aprovar movimentação' });
  }
});

app.post('/movements/:id/cancel', authenticate, requireAdmin, async (req, res) => {
  try {
    const movementResult = await pool.query('SELECT * FROM movements WHERE id = $1', [req.params.id]);
    
    if (movementResult.rows.length === 0) {
      return res.status(404).json({ message: 'Movimentação não encontrada' });
    }
    
    const movement = movementResult.rows[0];
    
    if (movement.status !== 'pending') {
      return res.status(400).json({ message: 'Movimentação não está pendente' });
    }
    
    await pool.query('UPDATE movements SET status = $1 WHERE id = $2', ['cancelled', req.params.id]);
    
    res.json({ message: 'Movimentação cancelada com sucesso' });
  } catch (error) {
    console.error('Cancel movement error:', error);
    res.status(500).json({ message: 'Erro ao cancelar movimentação' });
  }
});

// ==================== REPORTS ====================

app.get('/reports/dashboard', authenticate, async (req, res) => {
  try {
    // Total de peças
    const totalPartsResult = await pool.query('SELECT COUNT(*) as count FROM parts');
    const totalParts = parseInt(totalPartsResult.rows[0].count);
    
    // Estoque crítico
    const criticalStockResult = await pool.query('SELECT COUNT(*) as count FROM parts WHERE quantity <= min_stock');
    const criticalStock = parseInt(criticalStockResult.rows[0].count);
    
    // Movimentações hoje
    const todayMovementsResult = await pool.query(
      "SELECT COUNT(*) as count FROM movements WHERE DATE(created_at) = CURRENT_DATE"
    );
    const todayMovements = parseInt(todayMovementsResult.rows[0].count);
    
    // Movimentações pendentes
    const pendingMovementsResult = await pool.query("SELECT COUNT(*) as count FROM movements WHERE status = 'pending'");
    const pendingMovements = parseInt(pendingMovementsResult.rows[0].count);
    
    // Total de usuários
    const totalUsersResult = await pool.query('SELECT COUNT(*) as count FROM users');
    const totalUsers = parseInt(totalUsersResult.rows[0].count);
    
    // Valor total do estoque (soma de quantidade * custo médio se existir)
    const stockValueResult = await pool.query('SELECT SUM(quantity) as total FROM parts');
    const totalStockQuantity = parseInt(stockValueResult.rows[0].total) || 0;
    
    res.json({
      totalParts,
      criticalStock,
      todayMovements,
      pendingMovements,
      totalUsers,
      totalStockQuantity,
    });
  } catch (error) {
    console.error('Dashboard error:', error);
    res.status(500).json({ message: 'Erro ao carregar dashboard' });
  }
});

app.get('/reports/stock', authenticate, async (req, res) => {
  try {
    const { category_id, critical_only } = req.query;
    
    let query = `
      SELECT p.*, c.name as "categoryName" 
      FROM parts p 
      LEFT JOIN categories c ON p.category_id = c.id 
      WHERE 1=1
    `;
    const params = [];
    let paramIndex = 1;
    
    if (category_id) {
      query += ` AND p.category_id = $${paramIndex}`;
      params.push(category_id);
      paramIndex++;
    }
    
    if (critical_only === 'true') {
      query += ` AND p.quantity <= p.min_stock`;
    }
    
    query += ' ORDER BY p.name';
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Stock report error:', error);
    res.status(500).json({ message: 'Erro ao carregar relatório' });
  }
});

app.get('/reports/movements', authenticate, async (req, res) => {
  try {
    const { start_date, end_date, type, user_id } = req.query;
    
    let query = `
      SELECT m.*, p.name as "partName", u.name as "userName"
      FROM movements m 
      LEFT JOIN parts p ON m.part_id = p.id 
      LEFT JOIN users u ON m.user_id = u.id 
      WHERE 1=1
    `;
    const params = [];
    let paramIndex = 1;
    
    if (start_date) {
      query += ` AND m.created_at >= $${paramIndex}`;
      params.push(start_date);
      paramIndex++;
    }
    
    if (end_date) {
      query += ` AND m.created_at <= $${paramIndex}`;
      params.push(end_date);
      paramIndex++;
    }
    
    if (type) {
      query += ` AND m.type = $${paramIndex}`;
      params.push(type);
      paramIndex++;
    }
    
    if (user_id) {
      query += ` AND m.user_id = $${paramIndex}`;
      params.push(user_id);
      paramIndex++;
    }
    
    query += ' ORDER BY m.created_at DESC LIMIT 50';
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Movements report error:', error);
    res.status(500).json({ message: 'Erro ao carregar relatório' });
  }
});

app.get('/reports/consumption', authenticate, async (req, res) => {
  try {
    const { start_date, end_date, category_id } = req.query;
    
    let query = `
      SELECT p.name, p.id, SUM(m.quantity) as total_consumed
      FROM movements m 
      JOIN parts p ON m.part_id = p.id 
      WHERE m.type = 'saida'
    `;
    const params = [];
    let paramIndex = 1;
    
    if (start_date) {
      query += ` AND m.created_at >= $${paramIndex}`;
      params.push(start_date);
      paramIndex++;
    }
    
    if (end_date) {
      query += ` AND m.created_at <= $${paramIndex}`;
      params.push(end_date);
      paramIndex++;
    }
    
    if (category_id) {
      query += ` AND p.category_id = $${paramIndex}`;
      params.push(category_id);
      paramIndex++;
    }
    
    query += ' GROUP BY p.id, p.name ORDER BY total_consumed DESC LIMIT 20';
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Consumption report error:', error);
    res.status(500).json({ message: 'Erro ao carregar relatório' });
  }
});

app.get('/reports/audit', authenticate, requireAdmin, async (req, res) => {
  try {
    const { start_date, end_date, action, user_id } = req.query;
    
    let query = `
      SELECT a.*, u.name as "userName"
      FROM audit_logs a 
      LEFT JOIN users u ON a.user_id = u.id 
      WHERE 1=1
    `;
    const params = [];
    let paramIndex = 1;
    
    if (start_date) {
      query += ` AND a.created_at >= $${paramIndex}`;
      params.push(start_date);
      paramIndex++;
    }
    
    if (end_date) {
      query += ` AND a.created_at <= $${paramIndex}`;
      params.push(end_date);
      paramIndex++;
    }
    
    if (action) {
      query += ` AND a.action = $${paramIndex}`;
      params.push(action);
      paramIndex++;
    }
    
    if (user_id) {
      query += ` AND a.user_id = $${paramIndex}`;
      params.push(user_id);
      paramIndex++;
    }
    
    query += ' ORDER BY a.created_at DESC LIMIT 100';
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Audit report error:', error);
    res.status(500).json({ message: 'Erro ao carregar relatório' });
  }
});

app.get('/reports/export/csv', authenticate, async (req, res) => {
  try {
    const { type = 'parts' } = req.query;
    
    let query = '';
    let headers = [];
    
    if (type === 'parts') {
      query = 'SELECT id, name, description, quantity, min_stock, location FROM parts ORDER BY name';
      headers = ['ID', 'Nome', 'Descrição', 'Quantidade', 'Estoque Mínimo', 'Localização'];
    } else if (type === 'movements') {
      query = `SELECT m.id, m.type, m.quantity, m.status, m.created_at, p.name as part 
               FROM movements m LEFT JOIN parts p ON m.part_id = p.id ORDER BY m.created_at DESC`;
      headers = ['ID', 'Tipo', 'Quantidade', 'Status', 'Data', 'Peça'];
    }
    
    const result = await pool.query(query);
    
    let csv = headers.join(',') + '\n';
    result.rows.forEach(row => {
      csv += Object.values(row).map(val => `"${val || ''}"`).join(',') + '\n';
    });
    
    res.setHeader('Content-Type', 'text/csv');
    res.setHeader('Content-Disposition', `attachment; filename=export_${type}.csv`);
    res.send(csv);
  } catch (error) {
    console.error('Export CSV error:', error);
    res.status(500).json({ message: 'Erro ao exportar' });
  }
});

// ==================== USERS ====================

app.get('/users', authenticate, requireAdmin, async (req, res) => {
  try {
    const { search, role, active_only } = req.query;
    
    let query = 'SELECT id, name, email, role, created_at FROM users WHERE 1=1';
    const params = [];
    let paramIndex = 1;
    
    if (search) {
      query += ` AND (name ILIKE $${paramIndex} OR email ILIKE $${paramIndex})`;
      params.push(`%${search}%`);
      paramIndex++;
    }
    
    if (role) {
      query += ` AND role = $${paramIndex}`;
      params.push(role);
      paramIndex++;
    }
    
    query += ' ORDER BY name';
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Users error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.get('/users/:id', authenticate, async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, name, email, role, created_at FROM users WHERE id = $1',
      [req.params.id]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Usuário não encontrado' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('User error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

app.post('/users', authenticate, requireAdmin, async (req, res) => {
  try {
    const { name, email, password, role = 'user' } = req.body;
    
    // Check if email exists
    const existingUser = await pool.query('SELECT id FROM users WHERE email = $1', [email]);
    if (existingUser.rows.length > 0) {
      return res.status(400).json({ message: 'E-mail já cadastrado' });
    }
    
    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);
    
    const result = await pool.query(
      'INSERT INTO users (name, email, password, role) VALUES ($1, $2, $3, $4) RETURNING id, name, email, role',
      [name, email, hashedPassword, role]
    );
    
    res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('Create user error:', error);
    res.status(500).json({ message: 'Erro ao criar usuário' });
  }
});

app.put('/users/:id', authenticate, requireAdmin, async (req, res) => {
  try {
    const { name, email, role } = req.body;
    
    const result = await pool.query(
      'UPDATE users SET name = $1, email = $2, role = $3 WHERE id = $4 RETURNING id, name, email, role',
      [name, email, role, req.params.id]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Usuário não encontrado' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Update user error:', error);
    res.status(500).json({ message: 'Erro ao atualizar usuário' });
  }
});

app.put('/users/:id/password', authenticate, async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    
    // Get user
    const result = await pool.query('SELECT password FROM users WHERE id = $1', [req.params.id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Usuário não encontrado' });
    }
    
    const user = result.rows[0];
    
    // Verify current password (only admin can change own password or admin can change others)
    if (req.user.role !== 'admin' && req.user.id !== req.params.id) {
      return res.status(403).json({ message: 'Acesso negado' });
    }
    
    const validPassword = await bcrypt.compare(currentPassword, user.password);
    if (!validPassword) {
      return res.status(401).json({ message: 'Senha atual inválida' });
    }
    
    // Hash new password
    const hashedPassword = await bcrypt.hash(newPassword, 10);
    
    await pool.query('UPDATE users SET password = $1 WHERE id = $2', [hashedPassword, req.params.id]);
    
    res.json({ message: 'Senha atualizada com sucesso' });
  } catch (error) {
    console.error('Update password error:', error);
    res.status(500).json({ message: 'Erro ao atualizar senha' });
  }
});

app.delete('/users/:id', authenticate, requireAdmin, async (req, res) => {
  try {
    // Prevent deleting self
    if (req.params.id === req.user.id) {
      return res.status(400).json({ message: 'Não é possível excluir seu próprio usuário' });
    }
    
    const result = await pool.query('DELETE FROM users WHERE id = $1 RETURNING *', [req.params.id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Usuário não encontrado' });
    }
    
    res.json({ message: 'Usuário excluído com sucesso' });
  } catch (error) {
    console.error('Delete user error:', error);
    res.status(500).json({ message: 'Erro ao excluir usuário' });
  }
});

// ==================== CATEGORIES ====================

app.get('/categories', authenticate, async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM categories ORDER BY name');
    res.json(result.rows);
  } catch (error) {
    console.error('Categories error:', error);
    res.status(500).json({ message: 'Erro no servidor' });
  }
});

// ==================== Start Server ====================

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Express server running on http://0.0.0.0:${PORT}`);
  console.log(`API available at http://localhost:${PORT}`);
  console.log(`Database: almoxarifado_pcm@localhost:5432`);
});