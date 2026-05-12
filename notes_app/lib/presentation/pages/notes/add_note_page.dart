import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:notes_app/core/providers.dart';
import 'package:notes_app/core/theme/app_theme.dart';
import 'package:notes_app/core/utils/validators.dart';
import 'package:notes_app/data/models/note_model.dart';

class AddNotePage extends HookConsumerWidget {
  final NoteModel? existingNote;

  const AddNotePage({super.key, this.existingNote});

  bool get isEditing => existingNote != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final titleCtrl = useTextEditingController(text: existingNote?.title ?? '');
    final descCtrl =
        useTextEditingController(text: existingNote?.description ?? '');
    final selectedColor = useState(existingNote?.colorIndex ?? 0);
    final notesState = ref.watch(notesNotifierProvider);

    ref.listen<AsyncValue<void>>(notesNotifierProvider, (_, next) {
      if (next is AsyncData && next != const AsyncData(null)) {
        return;
      }
      if (next is AsyncData) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? 'Note updated!' : 'Note created!'),
            backgroundColor: AppTheme.primary,
          ),
        );
        context.pop();
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    });

    void save() async {
      if (!formKey.currentState!.validate()) return;
      final user = ref.read(currentUserProvider);
      if (user == null) return;

      if (isEditing) {
        await ref.read(notesNotifierProvider.notifier).updateNote(
              noteId: existingNote!.id,
              title: titleCtrl.text,
              description: descCtrl.text,
              colorIndex: selectedColor.value,
            );
      } else {
        await ref.read(notesNotifierProvider.notifier).createNote(
              userId: user.uid,
              title: titleCtrl.text,
              description: descCtrl.text,
              colorIndex: selectedColor.value,
            );
      }
      if (context.mounted) context.pop();
    }

    final bgColor = AppTheme.noteColors[selectedColor.value];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(
          isEditing ? 'Edit Note' : 'New Note',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        actions: [
          if (notesState is AsyncLoading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            )
          else
            TextButton.icon(
              onPressed: save,
              icon: const Icon(Icons.check_rounded, color: AppTheme.primary),
              label: Text(
                'Save',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
        ],
      ),
      body: Form(
        key: formKey,
        child: Column(
          children: [
            // Color picker
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: List.generate(AppTheme.noteColors.length, (i) {
                  final color = AppTheme.noteColors[i];
                  final isSelected = selectedColor.value == i;
                  return GestureDetector(
                    onTap: () => selectedColor.value = i,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      width: isSelected ? 32 : 28,
                      height: isSelected ? 32 : 28,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.border,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.3),
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                )
                              ]
                            : [],
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    TextFormField(
                      controller: titleCtrl,
                      validator: (v) => Validators.required(v, field: 'Title'),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                      decoration: InputDecoration(
                        hintText: 'Note title...',
                        hintStyle:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppTheme.textSecondary.withOpacity(0.5),
                                  fontWeight: FontWeight.w700,
                                ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        filled: false,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                    const Divider(color: AppTheme.border),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: descCtrl,
                      validator: (v) =>
                          Validators.required(v, field: 'Description'),
                      maxLines: null,
                      minLines: 10,
                      keyboardType: TextInputType.multiline,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppTheme.textPrimary,
                            height: 1.6,
                          ),
                      decoration: InputDecoration(
                        hintText: 'Start writing your note...',
                        hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.textSecondary.withOpacity(0.5),
                            ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
