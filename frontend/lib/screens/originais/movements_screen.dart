import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class MovementsScreen extends StatelessWidget {
  const MovementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimentações'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 15,
        itemBuilder: (context, index) {
          final isEntrada = index % 3 == 0;
          final isAjuste = index % 5 == 0;
          
          Color statusColor;
          String typeText;
          IconData iconData;
          
          if (isAjuste) {
            statusColor = AppColors.ajuste;
            typeText = 'Ajuste';
            iconData = Icons.edit;
          } else if (isEntrada) {
            statusColor = AppColors.entrada;
            typeText = 'Entrada';
            iconData = Icons.arrow_downward;
          } else {
            statusColor = AppColors.saida;
            typeText = 'Saída';
            iconData = Icons.arrow_upward;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: statusColor,
                child: Icon(iconData, color: AppColors.textWhite),
              ),
              title: Text('Parafuso M${index + 1}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('Tipo: $typeText'),
                  const SizedBox(height: 2),
                  const Text('Responsável: João Silva'),
                  const SizedBox(height: 2),
                  Text('Hoje, ${10 + index}:30'),
                ],
              ),
              trailing: Text(
                '${isEntrada ? '+' : '-'}${(index + 1) * 10} UN',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: statusColor,
                ),
              ),
              isThreeLine: true,
              onTap: () {
                // Detalhes da movimentação
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Nova movimentação
        },
        icon: const Icon(Icons.add),
        label: const Text('Nova Mov.'),
      ),
    );
  }
}