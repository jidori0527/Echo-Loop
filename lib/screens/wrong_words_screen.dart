import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/wrong_words_store.dart';
import 'wrong_word_review_screen.dart';

/// 错词本：展示听写/跟读中收集的错词，支持逐个删除与清空。
class WrongWordsScreen extends StatefulWidget {
  const WrongWordsScreen({super.key});

  @override
  State<WrongWordsScreen> createState() => _WrongWordsScreenState();
}

class _WrongWordsScreenState extends State<WrongWordsScreen> {
  @override
  void initState() {
    super.initState();
    WrongWordStore.instance.ensureLoaded();
  }

  Future<void> _confirmClear(AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.wrongWordsClear),
        content: Text(l10n.wrongWordsClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (ok == true) {
      await WrongWordStore.instance.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.wrongWordsTitle),
        actions: [
          ValueListenableBuilder<List<WrongWordEntry>>(
            valueListenable: WrongWordStore.instance.entries,
            builder: (context, entries, _) => entries.isEmpty
                ? const SizedBox.shrink()
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.wrongWordsReview,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const WrongWordReviewScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.school_outlined),
                      ),
                      IconButton(
                        tooltip: l10n.wrongWordsClear,
                        onPressed: () => _confirmClear(l10n),
                        icon: const Icon(Icons.delete_sweep_outlined),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      body: ValueListenableBuilder<List<WrongWordEntry>>(
        valueListenable: WrongWordStore.instance.entries,
        builder: (context, entries, _) {
          if (entries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.wrongWordsEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final sourceLabel = entry.lastSource == 'dictation'
                  ? l10n.wrongWordsSourceDictation
                  : entry.lastSource;
              return ListTile(
                title: Text(
                  entry.word,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$sourceLabel · ×${entry.count}'),
                    if (entry.wrongText != null)
                      Text(
                        l10n.wrongWordsWrote(entry.wrongText!),
                        style: const TextStyle(
                          color: Color(0xFFB3261E),
                          fontSize: 12,
                        ),
                      ),
                    if (entry.sourceSentence != null)
                      Text(
                        entry.sourceSentence!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                isThreeLine:
                    entry.wrongText != null || entry.sourceSentence != null,
                trailing: IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.close),
                  onPressed: () => WrongWordStore.instance.remove(entry.word),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
