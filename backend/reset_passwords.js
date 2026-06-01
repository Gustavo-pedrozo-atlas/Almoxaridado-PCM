import bcrypt from 'bcrypt';
import { Pool } from 'pg';

const pool = new Pool({
  host: 'localhost',
  port: 5432,
  database: 'almoxarifado_pcm',
  user: 'postgres',
  password: '@Atlas123',
});

async function resetPasswords() {
  try {
    // Senhas para teste
    const passwords = {
      'admin@pcm.com.br': 'admin123',
      'joao@pcm.com.br': 'user123',
      'maria@pcm.com.br': 'user123',
      'viewer@pcm.com.br': 'viewer123',
    };

    for (const [email, password] of Object.entries(passwords)) {
      const hashedPassword = await bcrypt.hash(password, 10);
      
      const result = await pool.query(
        'UPDATE users SET password = $1 WHERE email = $2 RETURNING id, name, email',
        [hashedPassword, email]
      );
      
      if (result.rows.length > 0) {
        console.log(`Senha atualizada para: ${email}`);
      } else {
        console.log(`Usuário não encontrado: ${email}`);
      }
    }
    
    console.log('\nProcesso concluído!');
    process.exit(0);
  } catch (error) {
    console.error('Erro:', error);
    process.exit(1);
  }
}

resetPasswords();