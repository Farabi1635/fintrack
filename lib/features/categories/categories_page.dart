import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/icons.dart';
import '../../core/widgets/fcard.dart';
import '../../database/models/models.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kategori'),
          bottom: const TabBar(tabs: [Tab(text: 'Pemasukan'), Tab(text: 'Pengeluaran')]),
        ),
        body: const TabBarView(children: [_CatList('income'), _CatList('expense')]),
      ),
    );
  }
}

class _CatList extends StatelessWidget {
  final String type;
  const _CatList(this.type);

  Future<void> _edit(BuildContext context, Category? c) async {
    final st = context.read<AppState>();
    final name = TextEditingController(text: c?.name ?? '');
    var icon = c?.icon ?? 'other';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(c == null ? 'Kategori baru' : 'Ubah kategori'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(controller: name, maxLength: 24, decoration: const InputDecoration(hintText: 'Nama kategori')),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final e in kIcons.entries)
                  InkWell(
                    onTap: () => setS(() => icon = e.key),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: icon == e.key ? C.forest : C.sage.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(e.value, size: 20, color: icon == e.key ? Colors.white : null),
                    ),
                  ),
              ]),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
          ],
        ),
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await st.saveCategory(Category(id: c?.id, name: name.text.trim(), type: type, icon: icon, isDefault: c?.isDefault ?? false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.catsOf(type);
    final col = type == 'income' ? C.income : C.expense;
    return Stack(children: [
      ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 90), children: [
        for (final c in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FCard(
              onTap: () => _edit(context, c),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                  child: Icon(iconOf(c.icon), color: col),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                if (!c.isDefault)
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      if (await confirmDialog(context, 'Hapus kategori?', 'Transaksi di kategori ini akan dipindahkan ke "Lainnya".')) {
                        await s.deleteCategory(c.id!);
                      }
                    },
                  ),
              ]),
            ),
          ),
      ]),
      Positioned(
        right: 20, bottom: 20,
        child: FloatingActionButton.extended(
          onPressed: () => _edit(context, null),
          backgroundColor: C.forest,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Kategori'),
        ),
      ),
    ]);
  }
}
