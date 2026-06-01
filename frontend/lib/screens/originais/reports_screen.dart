import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildReportCard(
            context,
            'Relatório de Estoque',
            'Lista completa de todas as peças e seus estoques atuais',
            Icons.inventory_2,
            AppColors.chart1,
          ),
          const SizedBox(height: 12),
          _buildReportCard(
            context,
            'Relatório de Movimentações',
            'Histórico de todas as movimentações por período',
            Icons.swap_horiz,
            AppColors.chart2,
          ),
          const SizedBox(height: 12),
          _buildReportCard(
            context,
            'Relatório de Consumo',
            'Análise de consumo de peças por período',
            Icons.trending_down,
            AppColors.chart3,
          ),
          const SizedBox(height: 12),
          _buildReportCard(
            context,
            'Relatório de Ajustes',
            'Todos os ajustes realizados no estoque',
            Icons.edit_note,
            AppColors.ajuste,
          ),
          const SizedBox(height: 12),
          _buildReportCard(
            context,
            'Relatório de Auditoria',
            'Log completo de todas as ações no sistema',
            Icons.security,
            AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          _buildReportCard(
            context,
            'Estoque Crítico',
            'Peças com estoque abaixo do mínimo ou zerado',
            Icons.warning,
            AppColors.stockCritico,
          ),
          const SizedBox(height: 24),
          
          // Filtros
          const Text(
            'Filtros',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Tipo de Relatório',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'estoque', child: Text('Estoque')),
                      DropdownMenuItem(value: 'movimentacoes', child: Text('Movimentações')),
                      DropdownMenuItem(value: 'consumo', child: Text('Consumo')),
                    ],
                    onChanged: (value) {},
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Data Início',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          readOnly: true,
                          onTap: () async {
                            // Selecionar data
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Data Fim',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          readOnly: true,
                          onTap: () async {
                            // Selecionar data
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Gerar PDF
                          },
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Exportar PDF'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // Gerar Excel
                          },
                          icon: const Icon(Icons.table_chart),
                          label: const Text('Exportar Excel'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: AppColors.textWhite),
        ),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Abrir relatório
        },
      ),
    );
  }
}