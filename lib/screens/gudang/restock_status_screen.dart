import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/restock_request_model.dart';
import '../../providers/restock_provider.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/gudang/restock_status_card.dart';
import 'restock_form_screen.dart';

class RestockStatusScreen extends StatefulWidget {
  const RestockStatusScreen({super.key});

  @override
  State<RestockStatusScreen> createState() => _RestockStatusScreenState();
}

class _RestockStatusScreenState extends State<RestockStatusScreen> {
  RestockStatus? filter;

  Widget buildFilterChip(String label, RestockStatus? value, int count) {
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: filter == value,
      onSelected: (_) => setState(() => filter = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restock = context.watch<RestockProvider>();
    final list = restock.byStatus(filter);

    Widget content;
    if (restock.isLoading && restock.requests.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (list.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.only(top: 48),
        child: EmptyStateView(
          icon: Icons.assignment_outlined,
          message: 'Belum ada pengajuan restock',
        ),
      );
    } else {
      content = Column(
        children: [
          for (final request in list) RestockStatusCard(request: request),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RestockFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Ajukan Restock'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            onRefresh: restock.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    buildFilterChip('Semua', null, restock.requests.length),
                    for (final status in RestockStatus.values)
                      buildFilterChip(
                        status.label,
                        status,
                        restock.countByStatus(status),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                content,
              ],
            ),
          ),
        ),
      ),
    );
  }
}