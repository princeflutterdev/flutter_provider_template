#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <feature_name_in_snake_case>"
  exit 1
fi

FEATURE_NAME="$1"

if ! [[ "$FEATURE_NAME" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Error: feature name must be snake_case (e.g. user_profile)."
  exit 1
fi

PASCAL_NAME=$(echo "$FEATURE_NAME" | awk -F'_' '{for (i=1; i<=NF; i++) printf toupper(substr($i,1,1)) substr($i,2)}')
BASE_DIR="lib/features/${FEATURE_NAME}"

if [ -d "$BASE_DIR" ]; then
  echo "Error: feature directory '$BASE_DIR' already exists."
  exit 1
fi

mkdir -p "${BASE_DIR}/domain" "${BASE_DIR}/data" "${BASE_DIR}/presentation"

cat <<EOF > "${BASE_DIR}/domain/${FEATURE_NAME}_model.dart"
class ${PASCAL_NAME}Model {
  const ${PASCAL_NAME}Model({
    required this.id,
    required this.title,
  });

  factory ${PASCAL_NAME}Model.fromJson(Map<String, dynamic> json) {
    return ${PASCAL_NAME}Model(
      id: json['id'] as String,
      title: json['title'] as String,
    );
  }

  final String id;
  final String title;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
    };
  }

  ${PASCAL_NAME}Model copyWith({
    String? id,
    String? title,
  }) {
    return ${PASCAL_NAME}Model(
      id: id ?? this.id,
      title: title ?? this.title,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ${PASCAL_NAME}Model &&
        other.id == id &&
        other.title == title;
  }

  @override
  int get hashCode => Object.hash(id, title);
}
EOF

cat <<EOF > "${BASE_DIR}/data/${FEATURE_NAME}_repository.dart"
import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../domain/${FEATURE_NAME}_model.dart';

class ${PASCAL_NAME}Repository {
  ${PASCAL_NAME}Repository(this._dio);

  // ignore: unused_field
  final Dio _dio;

  Future<List<${PASCAL_NAME}Model>> fetchItems() async {
    try {
      // TODO: Replace with live API endpoint.
      return const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
EOF

cat <<EOF > "${BASE_DIR}/presentation/${FEATURE_NAME}_viewmodel.dart"
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/${FEATURE_NAME}_repository.dart';
import '../domain/${FEATURE_NAME}_model.dart';

class ${PASCAL_NAME}ViewModel extends ChangeNotifier {
  ${PASCAL_NAME}ViewModel(this._repository);

  final ${PASCAL_NAME}Repository _repository;

  List<${PASCAL_NAME}Model> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  List<${PASCAL_NAME}Model> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadItems() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _repository.fetchItems();
      if (_isDisposed) return;
      _items = fetched;
    } on ApiException catch (e) {
      if (_isDisposed) return;
      _errorMessage = e.message;
    } catch (_) {
      if (_isDisposed) return;
      _errorMessage = 'Failed to load items.';
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
EOF

cat <<EOF > "${BASE_DIR}/presentation/${FEATURE_NAME}_screen.dart"
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/${FEATURE_NAME}_repository.dart';
import '${FEATURE_NAME}_viewmodel.dart';

class ${PASCAL_NAME}Screen extends StatelessWidget {
  const ${PASCAL_NAME}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<${PASCAL_NAME}ViewModel>(
      create: (context) =>
          ${PASCAL_NAME}ViewModel(context.read<${PASCAL_NAME}Repository>())
            ..loadItems(),
      child: const _${PASCAL_NAME}View(),
    );
  }
}

class _${PASCAL_NAME}View extends StatelessWidget {
  const _${PASCAL_NAME}View();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<${PASCAL_NAME}ViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('${PASCAL_NAME}')),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : viewModel.errorMessage != null
              ? Center(child: Text(viewModel.errorMessage!))
              : ListView.builder(
                  itemCount: viewModel.items.length,
                  itemBuilder: (context, index) {
                    final item = viewModel.items[index];
                    return ListTile(title: Text(item.title));
                  },
                ),
    );
  }
}
EOF

echo "Created feature '${FEATURE_NAME}' at ${BASE_DIR}"
