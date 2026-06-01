import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/service_locator.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _isLoading = false;
  Map<String, dynamic> _dashboardData = {};
  List<dynamic> _stockReport = [];
  List<dynamic> _movementsReport = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await serviceLocator.reportsService.getDashboardReport();

      if (mounted) {
        setState(() {
          if (result['success'] == true) {
            _dashboardData = result['data'] as Map<String, dynamic>;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        // Não mostra erro, apenas continua
      }
    }
  }

  Future<void> _loadStockReport() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await serviceLocator.reportsService.getStockReport();

      if (mounted) {
        setState(() {
          if (result['success'] == true) {
            _stockReport = result['data'] as List<dynamic>;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: 'Erro ao carregar relatório: ${e.toString()}',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.red,
        );
      }
    }
  }

  Future<void> _loadMovementsReport() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await serviceLocator.reportsService.getMovementsReport();

      if (mounted) {
        setState(() {
          if (result['success'] == true) {
            _movementsReport = result['data'] as List<dynamic>;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: 'Erro ao carregar relatório: ${e.toString()}',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.red,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboard,
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dashboard Cards
                  const Text(
                    'Visão Geral',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _buildDashboardCard(
                        'Total de Peças',
                        _dashboardData['totalParts']?.toString() ?? '0',
                        Icons.inventory_2,
                        AppColors.primary,
                      ),
                      _buildDashboardCard(
                        'Estoque Crítico',
                        _dashboardData['criticalStock']?.toString() ?? '0',
                        Icons.warning,
                        AppColors.stockMinimo,
                      ),
                      _buildDashboardCard(
                        'Movimentações Hoje',
                        _dashboardData['todayMovements']?.toString() ?? '0',
                        Icons.swap_horiz,
                        Colors.blue,
                      ),
                      _buildDashboardCard(
                        'Movimentações Pendentes',
                        _dashboardData['pendingMovements']?.toString() ?? '0',
                        Icons.pending_actions,
                        Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Ações de Relatórios
                  const Text(
                    'Relatórios Detalhados',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildReportAction(
                    'Relatório de Estoque',
                    'Visualizar todas as peças e suas quantidades',
                    Icons.inventory,
                    _loadStockReport,
                  ),
                  _buildReportAction(
                    'Relatório de Movimentações',
                    'Histórico completo de entradas e saídas',
                    Icons.history,
                    _loadMovementsReport,
                  ),
                  _buildReportAction(
                    'Relatório de Consumo',
                    'Análise de consumo de peças por período',
                    Icons.trending_down,
                    () => Fluttertoast.showToast(msg: 'Em desenvolvimento'),
                  ),
                  _buildReportAction(
                    'Relatório de Auditoria',
                    'Log de todas as operações no sistema',
                    Icons.security,
                    () => Fluttertoast.showToast(msg: 'Em desenvolvimento'),
                  ),
                  
                  // Relatórios carregados
                  if (_stockReport.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Relatório de Estoque',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStockReportTable(),
                  ],
                  
                  if (_movementsReport.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Relatório de Movimentações',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildMovementsReportList(),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildDashboardCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 28),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportAction(String title, String description, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(40),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildStockReportTable() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withAlpha(40)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Peça')),
            DataColumn(label: Text('Categoria')),
            DataColumn(label: Text('Quantidade')),
            DataColumn(label: Text('Mínimo')),
            DataColumn(label: Text('Status')),
          ],
          rows: _stockReport.map((item) {
            final quantity = item['quantity'] as int? ?? 0;
            final minStock = item['minStock'] as int? ?? 10;
            final isCritical = quantity <= minStock;
            
            return DataRow(
              cells: [
                DataCell(Text(item['name'] ?? '-')),
                DataCell(Text(item['categoryName'] ?? '-')),
                DataCell(Text('$quantity')),
                DataCell(Text('$minStock')),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isCritical ? AppColors.stockMinimo.withAlpha(40) : Colors.green.withAlpha(40),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isCritical ? 'Crítico' : 'Normal',
                      style: TextStyle(
                        color: isCritical ? AppColors.stockMinimo : Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMovementsReportList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _movementsReport.length > 10 ? 10 : _movementsReport.length,
      itemBuilder: (context, index) {
        final movement = _movementsReport[index];
        final status = movement['status'] ?? 'pending';
        final type = movement['type'] ?? 'saida';
        
        return ListTile(
          leading: Icon(
            type.toLowerCase() == 'entrada' ? Icons.arrow_downward : Icons.arrow_upward,
            color: type.toLowerCase() == 'entrada' ? Colors.green : Colors.orange,
          ),
          title: Text(movement['partName'] ?? '-'),
          subtitle: Text('${type.toUpperCase()} - ${movement['quantity']} un - ${movement['status']}'),
          trailing: Text(
            _formatDate(movement['createdAt']),
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        );
      },
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      final dateTime = DateTime.parse(date.toString());
      return '${dateTime.day}/${dateTime.month} ${dateTime.hour}:${dateTime.minute}';
    } catch (e) {
      return date.toString();
    }
  }
}