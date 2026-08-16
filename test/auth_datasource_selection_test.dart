import 'package:agriverse_app/core/config/env_config.dart';
import 'package:agriverse_app/core/network/api_client.dart';
import 'package:agriverse_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:agriverse_app/features/auth/data/datasources/mock_auth_remote_datasource.dart';
import 'package:agriverse_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:agriverse_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ProviderContainer createContainer() {
    return ProviderContainer(overrides: [dioProvider.overrideWithValue(Dio())]);
  }

  test('uses mock authentication when ENABLE_MOCK is true', () async {
    await EnvConfig.init('.env.dev');
    final container = createContainer();
    addTearDown(container.dispose);

    expect(
      container.read(authRemoteDataSourceProvider),
      isA<MockAuthRemoteDataSource>(),
    );
    expect(container.read(authRepositoryProvider), isA<AuthRepositoryImpl>());
  });

  test('uses real authentication when ENABLE_MOCK is false', () async {
    await EnvConfig.init('.env.staging');
    final container = createContainer();
    addTearDown(container.dispose);

    expect(
      container.read(authRemoteDataSourceProvider),
      isA<AuthRemoteDataSourceImpl>(),
    );
    expect(container.read(authRepositoryProvider), isA<AuthRepositoryImpl>());
  });
}
