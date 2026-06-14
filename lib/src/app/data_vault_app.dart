import 'package:flutter/material.dart';

import '../domain/repositories/vault_repository.dart';
import '../features/dashboard/dashboard_page.dart';
import '../infrastructure/local/encrypted_file_vault_repository.dart';
import '../infrastructure/local/in_memory_vault_repository.dart';

class DataVaultApp extends StatelessWidget {
  const DataVaultApp({super.key, this.repositoryBuilder});

  final VaultRepository Function(String masterPassword)? repositoryBuilder;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1C6B5A),
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Data Vault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        cardTheme: const CardThemeData(
          clipBehavior: Clip.antiAlias,
          margin: EdgeInsets.zero,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF56B79C),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: _VaultUnlockPage(repositoryBuilder: repositoryBuilder),
    );
  }
}

class _VaultUnlockPage extends StatefulWidget {
  const _VaultUnlockPage({this.repositoryBuilder});

  final VaultRepository Function(String masterPassword)? repositoryBuilder;

  @override
  State<_VaultUnlockPage> createState() => _VaultUnlockPageState();
}

class _VaultUnlockPageState extends State<_VaultUnlockPage> {
  final TextEditingController _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _unlocking = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Data Vault')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.lock_outline, size: 48, color: colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  'Unlock local vault',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter a master password. If this is your first run, it will create the encrypted local vault file.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _passwordController,
                  obscureText: !_showPassword,
                  decoration: InputDecoration(
                    labelText: 'Master password',
                    prefixIcon: const Icon(Icons.password),
                    suffixIcon: IconButton(
                      tooltip: _showPassword
                          ? 'Hide password'
                          : 'Show password',
                      onPressed: () {
                        setState(() => _showPassword = !_showPassword);
                      },
                      icon: Icon(
                        _showPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _unlock(),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _unlocking ? null : _unlock,
                  icon: const Icon(Icons.lock_open_outlined),
                  label: Text(_unlocking ? 'Unlocking...' : 'Unlock vault'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _unlock() async {
    final password = _passwordController.text;
    if (password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a master password.')));
      return;
    }

    final repository =
        widget.repositoryBuilder?.call(password) ??
        EncryptedFileVaultRepository(
          vaultFile: VaultFileLocation.defaultVaultFile(),
          masterPassword: password,
          initialSnapshot: InMemoryVaultRepository.seededSnapshot(),
        );

    setState(() => _unlocking = true);

    try {
      await repository.loadSnapshot();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _unlocking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to unlock the local vault.')),
      );
      return;
    }

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => DashboardPage(repository: repository),
      ),
    );
  }
}
