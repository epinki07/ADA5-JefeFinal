import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final created = user?.metadata.creationTime;
    final createdLabel = created == null
        ? 'No disponible'
        : '${created.year}-${created.month.toString().padLeft(2, '0')}-${created.day.toString().padLeft(2, '0')}';
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 36,
                          backgroundImage: user?.photoURL == null
                              ? null
                              : NetworkImage(user!.photoURL!),
                          child: user?.photoURL == null
                              ? const Icon(Icons.person, size: 36)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Correo: ${user?.email ?? 'No disponible'}'),
                      const SizedBox(height: 12),
                      Text('UID: ${user?.uid ?? 'No disponible'}'),
                      const SizedBox(height: 12),
                      Text('Fecha de creación: $createdLabel'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
