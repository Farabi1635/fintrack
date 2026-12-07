import 'package:flutter/material.dart';
import '../../database/models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/icons.dart';
import 'fcard.dart';

class TxTile extends StatelessWidget {
  final TransactionItem tx;
  final Category? cat;
  final VoidCallback? onTap;
  final bool showDate;
  const TxTile({super.key, required this.tx, required this.cat, this.onTap, this.showDate = false});

  @override
  Widget build(BuildContext context) {
    final inc = tx.type == 'income';
    final col = inc ? C.income : C.expense;
    return FCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
          child: Icon(iconOf(cat?.icon ?? ''), color: col),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(cat?.name ?? 'Tanpa kategori', style: const TextStyle(fontWeight: FontWeight.w700)),
            if (tx.note.isNotEmpty || showDate)
              Text(
                [if (tx.note.isNotEmpty) tx.note, if (showDate) dateShort(tx.date)].join(' • '),
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: C.grey, fontSize: 12.5),
              ),
          ]),
        ),
        Text('${inc ? '+' : '-'}${rp(tx.amount)}', style: TextStyle(color: col, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
