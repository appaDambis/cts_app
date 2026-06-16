import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/ticket_provider.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/custom_button.dart';

/// Form screen for creating a new support ticket.
class CreateTicketScreen extends ConsumerStatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  ConsumerState<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends ConsumerState<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final success = await ref.read(ticketProvider.notifier).createTicket(
          _titleCtrl.text.trim(),
          _descriptionCtrl.text.trim(),
        );

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      SnackbarUtils.showSuccess(context, 'Ticket created successfully!');
      context.pop();
    } else if (mounted) {
      final error = ref.read(ticketProvider).error;
      SnackbarUtils.showError(context, error ?? 'Failed to create ticket');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Ticket')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Describe your issue',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Provide details so we can help you faster',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withAlpha(150),
                    ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _titleCtrl,
                label: 'Title',
                hint: 'Brief summary of the issue',
                prefixIcon: Icons.title,
                validator: (v) => Validators.required(v, 'Title'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descriptionCtrl,
                label: 'Description',
                hint: 'Describe the issue in detail...',
                prefixIcon: Icons.description_outlined,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                keyboardType: TextInputType.multiline,
                validator: (v) => Validators.required(v, 'Description'),
              ),
              const SizedBox(height: 32),
              CustomButton(
                label: 'Submit Ticket',
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
                icon: Icons.send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
