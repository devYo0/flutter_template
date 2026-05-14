import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/screen_effect_mixin.dart';
import '../../domain/entities/profile.dart';
import '../../domain/providers/profile_provider.dart';
import '../providers/profile_screen_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenEffect(
      context,
      ref,
      profileScreenNotifierProvider.select((s) => s.effect),
    );

    final profileAsync = ref.watch(profileNotifierProvider);
    final isEditing =
        ref.watch(profileScreenNotifierProvider.select((s) => s.isEditing));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed:
                  ref.read(profileScreenNotifierProvider.notifier).startEditing,
            ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (profile) => isEditing
            ? _EditForm(profile: profile)
            : _ProfileView(profile: profile),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _ProfileView extends StatelessWidget {
  final Profile profile;
  const _ProfileView({required this.profile});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
        const SizedBox(height: 24),
        _Field(label: 'Name', value: profile.name),
        const SizedBox(height: 16),
        _Field(label: 'Email', value: profile.email),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;
  const _Field({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: Theme.of(context).colorScheme.outline)),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.bodyLarge),
        const Divider(height: 24),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _EditForm extends ConsumerStatefulWidget {
  final Profile profile;
  const _EditForm({required this.profile});

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late final _nameController =
      TextEditingController(text: widget.profile.name);
  late final _emailController =
      TextEditingController(text: widget.profile.email);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(profileScreenNotifierProvider.notifier).saveProfile(
          UpdateProfileRequest(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                v == null || v.isEmpty ? 'กรุณากรอกชื่อ' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                v == null || !v.contains('@') ? 'Email ไม่ถูกต้อง' : null,
          ),
          const SizedBox(height: 32),
          FilledButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: ref
                .read(profileScreenNotifierProvider.notifier)
                .cancelEditing,
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
