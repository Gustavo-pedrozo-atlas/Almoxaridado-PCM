import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/service_locator.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MovementsScreen extends StatefulWidget {
  const MovementsScreen({super.key});

  @override
  State<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends State<MovementsScreen> {
  bool _isLoading = false;
  List<dynamic> _movements = [];
  String _selectedType = '';
  String _selectedStatus = '';

  @override
  void initState() {
    super.initState();
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await serviceLocator.movementsService.getMovements(
        type: _selectedType.isNotEmpty ? _selectedType : null,
        status: _selectedStatus.isNotEmpty ? _selectedStatus : null,
      );

      if (mounted) {
        setState(() {
          if (result['success'] == true) {
            _movements = result['data'] as List<dynamic>;
          } else {
            _movements = [];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: 'Erro ao carregar movimentações: ${e.toString()}',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.red,
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pendente';
      case 'approved':
        return 'Aprovada';
      case 'cancelled':
        return 'Cancelada';
      case 'completed':
        return 'Concluída';
      default:
        return status;
    }
  }

  String _getTypeText(String type) {
    switch (type.toLowerCase()) {
      case 'entrada':
        return 'Entrada';
      case 'saida':
        return 'Saída';
      default:
        return type;
    }
  }

  void _showNewMovementDialog() {
    final quantityController = TextEditingController(text: '1');
    final reasonController = TextEditingController();
    String? selectedPartId;
    String selectedType = 'saida';
    
    // Get parts list first
    serviceLocator.partsService.getParts().then((result) {
      List<dynamic> parts = [];
      if (result['success'] == true) {
        parts = result['data'] as List<dynamic>;
      }
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: Text(selectedType == 'entrada' ? 'Nova Entrada' : 'Nova Saída'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(labelText: 'Tipo'),
                      items: const [
                        DropdownMenuItem(value: 'saida', child: Text('Saída')),
                        DropdownMenuItem(value: 'entrada', child: Text('Entrada')),
                      ],
                      onChanged: (value) {
                        setDialogState(() => selectedType = value!);
                      },
                    ),
                    if (parts.isEmpty)
                      const Text(
                        'Nenhuma peça cadastrada',
                        style: TextStyle(color: Colors.red),
                      )
                    else
                      DropdownButtonFormField<String>(
                        initialValue: selectedPartId,
                        decoration: const InputDecoration(labelText: 'Peça'),
                        hint: const Text('Selecione uma peça'),
                        items: parts.map((part) {
                          return DropdownMenuItem<String>(
                            value: part['id'] as String,
                            child: Text('${part['name']} (${part['quantity']} un)',
                                overflow: TextOverflow.ellipsis),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() => selectedPartId = value);
                        },
                      ),
                    TextField(
                      controller: quantityController,
                      decoration: const InputDecoration(labelText: 'Quantidade'),
                      keyboardType: TextInputType.number,
                    ),
                    TextField(
                      controller: reasonController,
                      decoration: const InputDecoration(labelText: 'Motivo/Observação'),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedPartId == null) {
                      Fluttertoast.showToast(
                        msg: 'Selecione uma peça',
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.TOP,
                        backgroundColor: Colors.red,
                      );
                      return;
                    }
                    Navigator.pop(context);
                    await _createMovement(
                      selectedType,
                      selectedPartId!,
                      int.tryParse(quantityController.text) ?? 1,
                      reasonController.text,
                    );
                  },
                  child: const Text('Salvar'),
                ),
              ],
            ),
          ),
        );
      }
    });
  }

  Future<void> _createMovement(String type, String partId, int quantity, String reason) async {
    try {
      final result = await serviceLocator.movementsService.createMovement({
        'type': type,
        'partId': partId,
        'quantity': quantity,
        'reason': reason,
        'status': 'pending',
      });

      if (mounted) {
        if (result['success'] == true) {
          Fluttertoast.showToast(
            msg: 'Movimentação ${type == 'entrada' ? 'de entrada' : 'de saída'} criada com sucesso!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP,
          );
          _loadMovements();
        } else {
          Fluttertoast.showToast(
            msg: result['error'] ?? 'Erro ao criar movimentação',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Erro: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        backgroundColor: Colors.red,
      );
    }
  }

  void _approveMovement(String id) async {
    try {
      final result = await serviceLocator.movementsService.approveMovement(id);

      if (mounted) {
        if (result['success'] == true) {
          Fluttertoast.showToast(
            msg: 'Movimentação aprovada com sucesso!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP,
          );
          _loadMovements();
        } else {
          Fluttertoast.showToast(
            msg: result['error'] ?? 'Erro ao aprovar movimentação',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Erro: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        backgroundColor: Colors.red,
      );
    }
  }

  void _cancelMovement(String id) async {
    try {
      final result = await serviceLocator.movementsService.cancelMovement(id);

      if (mounted) {
        if (result['success'] == true) {
          Fluttertoast.showToast(
            msg: 'Movimentação cancelada com sucesso!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP,
          );
          _loadMovements();
        } else {
          Fluttertoast.showToast(
            msg: result['error'] ?? 'Erro ao cancelar movimentação',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Erro: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimentações'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMovements,
            tooltip: 'Atualizar',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _movements.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.swap_horiz_outlined, size: 64, color: AppColors.textHint),
                      SizedBox(height: 16),
                      Text(
                        'Nenhuma movimentação registrada',
                        style: TextStyle(fontSize: 16, color: AppColors.textHint),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _movements.length,
                  itemBuilder: (context, index) {
                    final movement = _movements[index];
                    final status = movement['status'] ?? 'pending';
                    final type = movement['type'] ?? 'saida';
                    final isPending = status.toLowerCase() == 'pending';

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
                            color: type.toLowerCase() == 'entrada'
                                ? Colors.green.withAlpha(40)
                                : Colors.orange.withAlpha(40),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            type.toLowerCase() == 'entrada'
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: type.toLowerCase() == 'entrada' ? Colors.green : Colors.orange,
                          ),
                        ),
                        title: Text(
                          movement['partName'] ?? 'Peça não identificada',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Tipo: ${_getTypeText(type)}'),
                            Text('Quantidade: ${movement['quantity'] ?? 0}'),
                            if (movement['reason'] != null && movement['reason'].toString().isNotEmpty)
                              Text('Motivo: ${movement['reason']}'),
                            Text('Data: ${_formatDate(movement['createdAt'])}'),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(status).withAlpha(40),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _getStatusText(status),
                                style: TextStyle(
                                  color: _getStatusColor(status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            if (isPending) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.check, color: Colors.green),
                                    onPressed: () => _approveMovement(movement['id']),
                                    tooltip: 'Aprovar',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close, color: Colors.red),
                                    onPressed: () => _cancelMovement(movement['id']),
                                    tooltip: 'Cancelar',
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewMovementDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nova Movimentação'),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      final dateTime = DateTime.parse(date.toString());
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute}';
    } catch (e) {
      return date.toString();
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtros'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedType.isNotEmpty ? _selectedType : null,
              decoration: const InputDecoration(labelText: 'Tipo'),
              hint: const Text('Todos'),
              items: const [
                DropdownMenuItem(value: 'entrada', child: Text('Entrada')),
                DropdownMenuItem(value: 'saida', child: Text('Saída')),
              ],
              onChanged: (value) {
                setState(() => _selectedType = value ?? '');
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus.isNotEmpty ? _selectedStatus : null,
              decoration: const InputDecoration(labelText: 'Status'),
              hint: const Text('Todos'),
              items: const [
                DropdownMenuItem(value: 'pending', child: Text('Pendente')),
                DropdownMenuItem(value: 'approved', child: Text('Aprovada')),
                DropdownMenuItem(value: 'cancelled', child: Text('Cancelada')),
                DropdownMenuItem(value: 'completed', child: Text('Concluída')),
              ],
              onChanged: (value) {
                setState(() => _selectedStatus = value ?? '');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _selectedType = '';
                _selectedStatus = '';
              });
              _loadMovements();
            },
            child: const Text('Limpar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _loadMovements();
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
  }
}