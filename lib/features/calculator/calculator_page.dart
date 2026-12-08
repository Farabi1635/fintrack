import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/fcard.dart';
import '../transactions/transaction_form_page.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});
  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _e = ''; // ekspresi internal: angka, + - * / dan %
  bool _done = false;
  String _prev = '';

  static const _ops = '+-*/';
  static const _rows = [
    ['C', '⌫', '%', '/'],
    ['7', '8', '9', '*'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['000', '0', '.', '='],
  ];

  String get _lastNum => RegExp(r'(\d+\.?\d*)$').firstMatch(_e)?.group(0) ?? '';

  void _press(String k) {
    setState(() {
      if (k == 'C') {
        _e = '';
        _prev = '';
        _done = false;
        return;
      }
      if (k == '⌫') {
        if (_e.isNotEmpty) _e = _e.substring(0, _e.length - 1);
        _done = false;
        _prev = '';
        return;
      }
      if (k == '=') {
        final v = _calc();
        final t = v == null ? null : _plain(v);
        if (t != null) {
          _prev = _e;
          _e = t;
          _done = true;
        }
        return;
      }
      final isOp = _ops.contains(k);
      if (_done) {
        if (!isOp && k != '%') _e = '';
        _done = false;
        _prev = '';
      }
      if (isOp) {
        if (_e.isEmpty) {
          if (k == '-') _e = '-';
          return;
        }
        if (_e == '-') return;
        if (_ops.contains(_e[_e.length - 1])) {
          _e = _e.substring(0, _e.length - 1) + k;
        } else {
          _e += k;
        }
        return;
      }
      if (_e.length >= 40) return;
      if (k == '%') {
        if (_e.isNotEmpty && RegExp(r'[0-9%]$').hasMatch(_e)) _e += '%';
        return;
      }
      if (_e.endsWith('%')) return;
      if (k == '.') {
        final n = _lastNum;
        if (n.contains('.')) return;
        _e += n.isEmpty ? '0.' : '.';
        return;
      }
      if (k == '000') {
        final n = _lastNum;
        if (n.isEmpty || n == '0') return;
        _e += '000';
        return;
      }
      if (_lastNum == '0') {
        _e = _e.substring(0, _e.length - 1) + k;
      } else {
        _e += k;
      }
    });
  }

  double? _calc() {
    var s = _e;
    while (s.isNotEmpty && _ops.contains(s[s.length - 1])) {
      s = s.substring(0, s.length - 1);
    }
    if (s.isEmpty) return null;
    try {
      final v = _Parser(s).parse();
      if (v.isNaN || v.isInfinite) return null;
      return v;
    } catch (_) {
      return null;
    }
  }

  String? _plain(double v) {
    if (v.abs() >= 1e15) return null;
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    var s = v.toStringAsFixed(8);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  String _group(String d) {
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i > 0 && (d.length - i) % 3 == 0) b.write('.');
      b.write(d[i]);
    }
    return b.toString();
  }

  String _fmt(String raw) {
    if (raw.isEmpty) return '0';
    return raw
        .replaceAllMapped(RegExp(r'\d+\.?\d*'), (m) {
          final parts = m[0]!.split('.');
          final ip = _group(parts[0]);
          return parts.length > 1 ? '$ip,${parts[1]}' : ip;
        })
        .replaceAll('*', '×')
        .replaceAll('/', '÷')
        .replaceAll('-', '−');
  }

  int? get _amount {
    final v = _calc();
    if (v == null) return null;
    final n = v.round();
    return (n >= 1 && n < 1000000000000) ? n : null;
  }

  void _toTx(String type) {
    final a = _amount;
    if (a == null) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => TransactionFormPage(type: type, initialAmount: a)));
  }

  @override
  Widget build(BuildContext context) {
    final v = _calc();
    final preview = (!_done && v != null && RegExp(r'[+\-*/%]').hasMatch(_e.replaceFirst(RegExp(r'^-'), ''))) ? _plain(v) : null;
    final small = _done ? '${_fmt(_prev)} =' : (preview != null ? _fmt(_e) : '');
    final big = _done ? _fmt(_e) : (preview != null ? _fmt(preview) : _fmt(_e));
    final a = _amount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
      child: Column(children: [
        const Padding(
          padding: EdgeInsets.only(left: 5),
          child: Align(alignment: Alignment.centerLeft, child: Text('Kalkulator', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
        ),
        const SizedBox(height: 10),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: FCard(
              child: SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(small.isEmpty ? ' ' : small, style: const TextStyle(fontSize: 16, color: C.grey)),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(big, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800)),
                  ),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: a == null ? null : () => _toTx('income'),
                style: FilledButton.styleFrom(backgroundColor: C.income, minimumSize: const Size.fromHeight(46)),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Pemasukan'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: a == null ? null : () => _toTx('expense'),
                style: FilledButton.styleFrom(backgroundColor: C.expense, minimumSize: const Size.fromHeight(46)),
                icon: const Icon(Icons.remove_rounded),
                label: const Text('Pengeluaran'),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 5),
        Expanded(
          flex: 6,
          child: Column(children: [
            for (final row in _rows)
              Expanded(
                child: Row(children: [
                  for (final k in row) Expanded(child: _Key(k: k, onTap: () => _press(k))),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _Key extends StatelessWidget {
  final String k;
  final VoidCallback onTap;
  const _Key({required this.k, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isOp = '+-*/'.contains(k);
    final isUtil = k == 'C' || k == '⌫' || k == '%';
    final isEq = k == '=';
    final bg = isEq ? cs.primary : (isOp ? cs.primaryContainer : (isUtil ? cs.surfaceContainerHigh : cs.surface));
    final fg = isEq ? cs.onPrimary : (isOp ? cs.primary : cs.onSurface);
    final label = const {'/': '÷', '*': '×', '-': '−', '.': ','}[k] ?? k;
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Center(child: Text(label, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: fg))),
        ),
      ),
    );
  }
}

class _Parser {
  final String s;
  int i = 0;
  _Parser(this.s);

  double parse() {
    final v = _expr();
    if (i != s.length) throw const FormatException('x');
    return v;
  }

  double _expr() {
    var v = _term();
    while (i < s.length && (s[i] == '+' || s[i] == '-')) {
      final op = s[i++];
      final r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  double _term() {
    var v = _factor();
    while (i < s.length && (s[i] == '*' || s[i] == '/')) {
      final op = s[i++];
      final r = _factor();
      if (op == '/') {
        if (r == 0) throw const FormatException('div0');
        v /= r;
      } else {
        v *= r;
      }
    }
    return v;
  }

  double _factor() {
    var neg = false;
    if (i < s.length && s[i] == '-') {
      neg = true;
      i++;
    }
    var v = _num();
    while (i < s.length && s[i] == '%') {
      v /= 100;
      i++;
    }
    return neg ? -v : v;
  }

  double _num() {
    final st = i;
    while (i < s.length && RegExp(r'[0-9.]').hasMatch(s[i])) {
      i++;
    }
    if (st == i) throw const FormatException('num');
    var t = s.substring(st, i);
    if (t.endsWith('.')) t = '${t}0';
    return double.parse(t);
  }
}
