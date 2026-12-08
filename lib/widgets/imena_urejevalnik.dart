import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/aplikacija.dart';
import '../theme/app_theme.dart';
import 'skupno.dart';

/// Neobvezna imena igralcev. Imena so skupna vsem igram in se shranijo,
/// zato jih vpišeš samo enkrat.
class ImenaUrejevalnik extends ConsumerStatefulWidget {
  const ImenaUrejevalnik({super.key, required this.steviloIgralcev});

  final int steviloIgralcev;

  @override
  ConsumerState<ImenaUrejevalnik> createState() => _ImenaUrejevalnikState();
}

class _ImenaUrejevalnikState extends ConsumerState<ImenaUrejevalnik> {
  final List<TextEditingController> _ctrl = [];

  TextEditingController _za(int i) {
    while (_ctrl.length <= i) {
      final imena = ref.read(aplikacijaProvider).imena;
      final j = _ctrl.length;
      _ctrl.add(TextEditingController(text: j < imena.length ? imena[j] : ''));
    }
    return _ctrl[i];
  }

  @override
  void dispose() {
    for (final c in _ctrl) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(aplikacijaProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Razdelek(
          'Imena igralcev',
          pojasnilo: 'Neobvezno. Imena se shranijo in veljajo za vse igre.',
        ),
        for (var i = 0; i < widget.steviloIgralcev; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.barvaIgralca(i).withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.barvaIgralca(i)),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.barvaIgralca(i),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _za(i),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: i + 1 < widget.steviloIgralcev
                        ? TextInputAction.next
                        : TextInputAction.done,
                    maxLength: 16,
                    style: const TextStyle(color: AppTheme.besedilo),
                    onChanged: (t) => controller.nastaviIme(i, t),
                    decoration: InputDecoration(
                      isDense: true,
                      counterText: '',
                      hintText: 'Igralec ${i + 1}',
                      hintStyle: const TextStyle(color: AppTheme.besediloTiho),
                      filled: true,
                      fillColor: AppTheme.povrsina,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: AppTheme.barvaIgralca(i)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
