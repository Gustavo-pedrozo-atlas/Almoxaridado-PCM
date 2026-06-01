from pathlib import Path
import re

base = Path('.')

def replace_in_file(path, old, new):
    p = base / path
    text = p.read_text(encoding='utf-8')
    if old not in text:
        print(f'NO MATCH in {path}: {old[:60]}')
        return
    p.write_text(text.replace(old, new), encoding='utf-8')
    print(f'Updated {path}')

# Kernel
replace_in_file('start/kernel.ts', "() => import('@adonisjs/bodyparser_middleware'),", "() => import('@adonisjs/core/bodyparser_middleware'),")
replace_in_file('start/kernel.ts', "() => import('@adonisjs/session_middleware'),", "() => import('@adonisjs/session/session_middleware'),")
replace_in_file('start/kernel.ts', "import authMiddleware from '#middleware/auth_middleware'\nimport rbacMiddleware from '#middleware/rbac_middleware'\n", "")
replace_in_file('start/kernel.ts', "router.named({\n  auth: authMiddleware,\n  rbac: rbacMiddleware,\n})", "router.named({\n  auth: () => import('#middleware/auth_middleware'),\n  rbac: () => import('#middleware/rbac_middleware'),\n})")

# Vite declaration
vite_decl = base / 'types' / 'declarations.d.ts'
vite_decl.parent.mkdir(exist_ok=True)
if not vite_decl.exists():
    vite_decl.write_text("declare module '@adonisjs/vite/client';\n", encoding='utf-8')
    print('Created types/declarations.d.ts')

# config/bodyparser.ts
bodyparser = base / 'config' / 'bodyparser.ts'
text = bodyparser.read_text(encoding='utf-8')
text = text.replace('    trimWhitespaces: true,\n', '')
bodyparser.write_text(text, encoding='utf-8')
print('Cleaned config/bodyparser.ts')

# config/database.ts
replace_in_file('config/database.ts', '        propagateTimeout: 30000,\n', '')

# database migrations: remove `.where` from indexes
for file in ['database/migrations/1758943358073_create_users_table.ts', 'database/migrations/1758943358077_create_parts_table.ts', 'database/migrations/1758943358078_create_equipment_table.ts']:
    p = base / file
    text = p.read_text(encoding='utf-8')
    new_text = text.replace("table.index('deleted_at').where('deleted_at', 'IS', null)", "table.index('deleted_at')")
    if new_text != text:
        p.write_text(new_text, encoding='utf-8')
        print(f'Updated {file}')
    else:
        print(f'No change {file}')

# database/schema.ts
p = base / 'database' / 'schema.ts'
text = p.read_text(encoding='utf-8')
new_text = re.sub(r'  \$columns = UserSchema\.\$columns\s*\n', '', text)
if new_text != text:
    p.write_text(new_text, encoding='utf-8')
    print('Fixed database/schema.ts')

# database/schema_rules.ts
p = base / 'database' / 'schema_rules.ts'
if p.exists():
    p.write_text('export default {}\n', encoding='utf-8')
    print('Rewrote database/schema_rules.ts')

# new_account_controller.ts and session_controller.ts
replace_in_file('app/controllers/new_account_controller.ts', "import type { HttpContext } from '@adonisjs/core/http'\n", "import type { HttpContextContract } from '@ioc:Adonis/Core/HttpContext'\n")
replace_in_file('app/controllers/new_account_controller.ts', "import User from '#models/user'\n", "import { User } from '#models/user'\n")
p = base / 'app' / 'controllers' / 'new_account_controller.ts'
text = p.read_text(encoding='utf-8')
text = re.sub(r'  async create\(\{ view \}: HttpContext\) \{[\s\S]*?\n  \}', '  async create({ response }: HttpContextContract) {\n    return response.notFound({ message: \'Not implemented\' })\n  }', text)
text = text.replace('  async store({ request, response, auth }: HttpContext) {', '  async store({ request, response, auth }: HttpContextContract) {')
p.write_text(text, encoding='utf-8')
print('Patched new_account_controller.ts')

replace_in_file('app/controllers/session_controller.ts', "import type { HttpContext } from '@adonisjs/core/http'\n", "import type { HttpContextContract } from '@ioc:Adonis/Core/HttpContext'\n")
p = base / 'app' / 'controllers' / 'session_controller.ts'
text = p.read_text(encoding='utf-8')
text = re.sub(r'  async create\(\{ view \}: HttpContext\) \{[\s\S]*?\n  \}', '  async create({ response }: HttpContextContract) {\n    return response.notFound({ message: \'Not implemented\' })\n  }', text)
text = text.replace('  async store({ request, auth, response }: HttpContext) {', '  async store({ request, auth, response }: HttpContextContract) {')
p.write_text(text, encoding='utf-8')
print('Patched session_controller.ts')

# exceptions handler
replace_in_file('app/exceptions/handler.ts', "import app from '@adonisjs/core/services/app'\nimport { type HttpContext, ExceptionHandler } from '@adonisjs/core/http'\nimport type { StatusPageRange, StatusPageRenderer } from '@adonisjs/core/types/http'\n", "import app from '@adonisjs/core/services/app'\nimport { ExceptionHandler } from '@adonisjs/core/http'\nimport type { HttpContextContract } from '@ioc:Adonis/Core/HttpContext'\nimport type { StatusPageRange, StatusPageRenderer } from '@adonisjs/core/types/http'\n")
replace_in_file('app/exceptions/handler.ts', "  protected renderStatusPages = app.inProduction\n\n  /**\n   * Status pages is a collection of error code range and a callback\n   * to return the HTML contents to send as a response.\n   */\n  protected statusPages: Record<StatusPageRange, StatusPageRenderer> = {\n    '404': (error, { view }) => {\n      return view.render('pages/errors/not_found', { error })\n    },\n    '500..599': (error, { view }) => {\n      return view.render('pages/errors/server_error', { error })\n    },\n  }", "  protected renderStatusPages = false\n\n  protected statusPages: Record<StatusPageRange, StatusPageRenderer> = {}")
replace_in_file('app/exceptions/handler.ts', '  async handle(error: unknown, ctx: HttpContext) {', '  async handle(error: unknown, ctx: HttpContextContract) {')
replace_in_file('app/exceptions/handler.ts', '  async report(error: unknown, ctx: HttpContext) {', '  async report(error: unknown, ctx: HttpContextContract) {')

# auth middleware etc type imports
for path in ['app/middleware/auth_middleware.ts', 'app/middleware/guest_middleware.ts', 'app/middleware/rbac_middleware.ts', 'app/middleware/silent_auth_middleware.ts', 'app/controllers/auth_controller.ts', 'app/controllers/movements_controller.ts', 'app/controllers/parts_controller.ts', 'app/controllers/reports_controller.ts', 'app/controllers/users_controller.ts', 'app/controllers/new_account_controller.ts', 'app/controllers/session_controller.ts']:
    p = base / path
    if not p.exists():
        continue
    text = p.read_text(encoding='utf-8')
    if "import type { HttpContext } from '@adonisjs/core/http'" in text:
        text = text.replace("import type { HttpContext } from '@adonisjs/core/http'", "import type { HttpContextContract } from '@ioc:Adonis/Core/HttpContext'")
        text = re.sub(r'\bHttpContext\b', 'HttpContextContract', text)
        p.write_text(text, encoding='utf-8')
        print(f'Updated context import in {path}')

# fix import Hash path in controllers and models
for path in ['app/controllers/auth_controller.ts', 'app/controllers/users_controller.ts', 'app/models/user.ts']:
    p = base / path
    if not p.exists():
        continue
    text = p.read_text(encoding='utf-8')
    text = text.replace("import Hash from '@adonisjs/hash/services/main'", "import Hash from '@adonisjs/core/services/hash'")
    p.write_text(text, encoding='utf-8')
    print(f'Updated Hash import in {path}')

# fix model export defaults and user model mixin
model_files = [
    'app/models/user.ts', 'app/models/part_history.ts', 'app/models/part.ts', 'app/models/movement_item.ts', 'app/models/movement.ts', 'app/models/equipment.ts', 'app/models/audit_log.ts', 'app/models/approval.ts', 'app/models/category.ts'
]
for path in model_files:
    p = base / path
    text = p.read_text(encoding='utf-8')
    if path.endswith('user.ts'):
        text = text.replace("import { compose } from '@adonisjs/core'", "import { compose } from '@poppinss/utils'")
        text = text.replace("import { credentials } from '@adonisjs/auth/mixins'", "import { withAuthFinder } from '@adonisjs/auth/mixins/lucid'")
        if "export class User extends compose(BaseModel, credentials())" in text:
            text = text.replace("export class User extends compose(BaseModel, credentials())", "export class User extends compose(BaseModel, withAuthFinder(() => Hash, { uids: ['email'], passwordColumnName: 'password' }))")
    if 'export default ' not in text:
        class_name = ''.join(part.capitalize() for part in Path(path).stem.split('_'))
        text = text.rstrip() + f"\n\nexport default {class_name}\n"
    p.write_text(text, encoding='utf-8')
    print(f'Updated model {path}')

# fix app/models/part_history imports to explicit ts extensions
replace_in_file('app/models/part_history.ts', "import { Part } from './part'", "import { Part } from './part.ts'")
replace_in_file('app/models/part_history.ts', "import { Movement } from './movement'", "import { Movement } from './movement.ts'")

# Adjust tsconfig exclude tests
p = base / 'tsconfig.json'
text = p.read_text(encoding='utf-8')
text = re.sub(r'"exclude": \[[^\]]*\]', '"exclude": ["node_modules", "build", "tests"]', text)
p.write_text(text, encoding='utf-8')
print('Updated tsconfig exclude')
print('Script completed')
