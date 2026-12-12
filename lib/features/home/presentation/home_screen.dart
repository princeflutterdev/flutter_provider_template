import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_shimmer.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/home_repository.dart';
import 'home_viewmodel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userName = context.select<AuthProvider, String?>(
      (provider) => provider.user?.name,
    );

    return ChangeNotifierProvider<HomeViewModel>(
      create: (context) =>
          HomeViewModel(context.read<HomeRepository>())..loadItems(),
      child: _HomeView(userName: userName),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.userName});

  final String? userName;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(userName != null ? 'Hello, $userName' : 'Home'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: _buildBody(context, viewModel, theme),
    );
  }

  Widget _buildBody(
    BuildContext context,
    HomeViewModel viewModel,
    ThemeData theme,
  ) {
    if (viewModel.isLoading && viewModel.items.isEmpty) {
      return const TodoListShimmer();
    }

    if (viewModel.errorMessage != null && viewModel.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                viewModel.errorMessage!,
                style: TextStyle(color: theme.colorScheme.error),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: viewModel.loadItems,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.refreshItems,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.items.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = viewModel.items[index];
          return Card(
            child: CheckboxListTile(
              value: item.isCompleted,
              onChanged: (_) async {
                await viewModel.toggleItem(item.id);
                if (!context.mounted) return;
                final error = viewModel.errorMessage;
                if (error != null) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(error),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                }
              },
              title: Text(
                item.title,
                style: TextStyle(
                  decoration: item.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
              subtitle: Text(item.subtitle),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          );
        },
      ),
    );
  }
}
