import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(const AuthProfileRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final email = user?.email ?? 'Unknown';
        return Scaffold(
          appBar: AppBar(
            title: const Text('Home'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  email,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const Divider(height: 32),
                Text(
                  'API Response',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _buildApiResponse(state),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final user = FirebaseAuth.instance.currentUser;
                      debugPrint('=== DEBUG TOKEN INSPECTION ===');
                      debugPrint('Current user: ${user?.email} (uid: ${user?.uid})');
                      if (user != null) {
                        final token = await user.getIdToken();
                        if (token == null) {
                          debugPrint('Token is null!');
                        } else {
                          debugPrint('Token length: ${token.length}');
                          debugPrint('Token prefix: ${token.length > 30 ? token.substring(0, 30) : token}...');
                          final parts = token.split('.');
                          debugPrint('JWT parts: ${parts.length} (expect 3 for valid JWT)');
                          if (parts.length == 3) {
                            try {
                              final payload = String.fromCharCodes(
                                base64Url.decode(base64Url.normalize(parts[1])),
                              );
                              debugPrint('Token payload: $payload');
                            } catch (_) {}
                          }
                        }
                      }
                      debugPrint('=== END DEBUG ===');
                    },
                    icon: const Icon(Icons.bug_report, size: 18),
                    label: const Text('Debug Token'),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<AuthBloc>().add(
                            const AuthLogoutRequested(),
                          );
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildApiResponse(AuthState state) {
    if (state is AuthProfileLoaded) {
      return SingleChildScrollView(
        child: Text(
          state.profile.entries.map((e) => '${e.key}: ${e.value}').join('\n'),
          style: const TextStyle(fontFamily: 'monospace'),
        ),
      );
    }
    if (state is AuthProfileError) {
      return Text(
        'Error: ${state.message}',
        style: TextStyle(color: Colors.red.shade700, fontFamily: 'monospace'),
      );
    }
    if (state is AuthAuthenticated) {
      return const Center(child: CircularProgressIndicator());
    }
    return const SizedBox.shrink();
  }
}
