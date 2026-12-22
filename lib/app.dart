import 'package:financeassignment/core/network/api_client.dart';
import 'package:financeassignment/core/network/cached_api.dart';
import 'package:financeassignment/core/theme/app_theme.dart';
import 'package:financeassignment/features/account/data/repositories/account_repository_impl.dart';
import 'package:financeassignment/features/account/domain/repositories/account_repository.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_bloc.dart';
import 'package:financeassignment/features/account/presentation/bloc/account_event.dart';
import 'package:financeassignment/features/beneficiaries/data/repositories/beneficiaries_repository_impl.dart';
import 'package:financeassignment/features/beneficiaries/domain/repositories/beneficiaries_repository.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:financeassignment/features/beneficiaries/presentation/pages/beneficiaries_page.dart';
import 'package:financeassignment/features/top_up/data/repositories/top_up_repository_impl.dart';
import 'package:financeassignment/features/top_up/domain/repositories/top_up_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.apiClient, required this.cachedApi});

  final ApiClient apiClient;
  final CachedApi cachedApi;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "eWallet",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AccountRepository>(
            create: (_) => AccountRepositoryImpl(cachedApi: cachedApi),
          ),
          RepositoryProvider<BeneficiariesRepository>(
            create: (_) => BeneficiariesRepositoryImpl(
              apiClient: apiClient,
              cachedApi: cachedApi,
            ),
          ),
          RepositoryProvider<TopUpRepository>(
            create: (_) => TopUpRepositoryImpl(apiClient: apiClient),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) =>
                  AccountBloc(repository: context.read<AccountRepository>())
                    ..add(const AccountLoadRequested()),
            ),
            BlocProvider(
              create: (context) => BeneficiariesBloc(
                repository: context.read<BeneficiariesRepository>(),
              )..add(const BeneficiariesLoadRequested()),
            ),
          ],
          child: const BeneficiariesPage(),
        ),
      ),
    );
  }
}
