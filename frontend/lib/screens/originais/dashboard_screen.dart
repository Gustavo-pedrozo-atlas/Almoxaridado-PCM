import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Painel Executivo',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Visão estratégica de estoque e operações industriais.',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final count = width >= 1180 ? 4 : width >= 820 ? 2 : 1;

              return GridView.count(
                crossAxisCount: count,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: count == 4 ? 1.65 : 2.15,
                children: [
                  _buildKpiCard(
                    title: 'Total de Peças',
                    value: '1.234',
                    delta: '+8.4%',
                    icon: Icons.inventory_2,
                    color: AppColors.atlasBlue,
                  ),
                  _buildKpiCard(
                    title: 'Estoque Crítico',
                    value: '23',
                    delta: '+12.5%',
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.statusCritical,
                  ),
                  _buildKpiCard(
                    title: 'Movimentações Hoje',
                    value: '45',
                    delta: '-6.8%',
                    icon: Icons.swap_horiz,
                    color: AppColors.chart2,
                  ),
                  _buildKpiCard(
                    title: 'Usuários Ativos',
                    value: '12',
                    delta: '+4.1%',
                    icon: Icons.people,
                    color: AppColors.atlasAccent,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 1120;
              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildChartCard('Consumo Mensal', 'Entradas vs Saídas', AppColors.chart1),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: _buildSummaryPanel()),
                      ],
                    )
                  : Column(
                      children: [
                        _buildChartCard('Consumo Mensal', 'Entradas vs Saídas', AppColors.chart1),
                        const SizedBox(height: 14),
                        _buildSummaryPanel(),
                      ],
                    );
            },
          ),
          const SizedBox(height: 20),
          _buildSectionHeader('Movimentações Recentes', 'Últimas entradas, saídas e ajustes do almoxarifado'),
          const SizedBox(height: 12),
          _buildRecentMovements(),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String delta,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withAlpha(22)),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 18, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withAlpha(24),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: color),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withAlpha(28),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(delta, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          Container(
            height: 30,
            decoration: BoxDecoration(
              color: color.withAlpha(16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text('Tendência positiva', style: TextStyle(color: color.withAlpha(230), fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(String title, String subtitle, Color accentColor) {
    return Container(
      height: 280,
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              Icon(Icons.show_chart, size: 22, color: accentColor),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.graySurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timeline, size: 42, color: AppColors.textHint),
                    const SizedBox(height: 10),
                    const Text('Gráfico de consumo em construção', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryPanel() {
    return Container(
      height: 280,
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Resumo de Estoque', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          _buildSummaryTile('Estoque crítico', '23 itens', AppColors.statusCritical),
          _buildSummaryTile('Média de consumo', '185/dia', AppColors.atlasBlue),
          _buildSummaryTile('Reposição média', '4 dias', AppColors.atlasAccent),
          const Spacer(),
          const Text('Visão rápida', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _MetricBadge(label: 'Utilização 92%', color: AppColors.atlasBlue),
              _MetricBadge(label: 'Disp. 98%', color: AppColors.success),
              _MetricBadge(label: 'Risco baixo', color: AppColors.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTile(String title, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }

  Widget _buildRecentMovements() {
    return Column(
      children: List.generate(4, (index) {
        final isEntrada = index % 2 == 0;
        final badgeColor = isEntrada ? AppColors.entrada : AppColors.saida;
        final badgeLabel = isEntrada ? 'Entrada' : 'Saída';
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(radius: 16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: badgeColor.withAlpha(34), borderRadius: BorderRadius.circular(14)),
                child: Icon(isEntrada ? Icons.arrow_downward : Icons.arrow_upward, color: badgeColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Parafuso M${index + 1}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    const SizedBox(height: 6),
                    Text('Responsável: João Silva · ${10 + index}:30', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              _StatusPill(label: badgeLabel, color: badgeColor),
              const SizedBox(width: 12),
              Text(
                '${isEntrada ? '+' : '-'}${(index + 1) * 10} UN',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: badgeColor),
              ),
            ],
          ),
        );
      }),
    );
  }

  BoxDecoration _cardDecoration({double radius = 20}) {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 18, offset: const Offset(0, 10))],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _MetricBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(14)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}
