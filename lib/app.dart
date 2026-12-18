import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/database/BantuanDatabase.dart';
import 'data/repository/RepositoryKategori.dart';
import 'data/repository/RepositoryKategoriSqlite.dart';
import 'data/repository/RepositoryPeriodeBudget.dart';
import 'data/repository/RepositoryPeriodeBudgetSqlite.dart';
import 'data/repository/RepositoryProfil.dart';
import 'data/repository/RepositoryProfilLokal.dart';
import 'data/repository/RepositoryTransaksi.dart';
import 'data/repository/RepositoryTransaksiApi.dart';
import 'data/repository/RepositoryTransaksiSqlite.dart';
import 'inti/routing/RuteAplikasi.dart';
import 'inti/tema/Tema.dart';
import 'layanan/LayananAuth.dart';
import 'layanan/LayananNotifikasi.dart';
import 'provider/ProviderAuth.dart';
import 'provider/ProviderKategori.dart';
import 'provider/ProviderOnboarding.dart';
import 'provider/ProviderPengaturan.dart';
import 'provider/ProviderProfil.dart';
import 'provider/ProviderTransaksi.dart';

// Default SQLite agar APK rilis tetap berfungsi tanpa backend di HP fisik.
RepositoryTransaksi pilihRepositoriTransaksi(
  BantuanDatabase db, {
  bool? pakaiApi,
}) {
  final api = pakaiApi ?? const bool.fromEnvironment('PAKAI_API');
  if (!api) return RepositoryTransaksiSqlite(db);
  return RepositoryTransaksiApi(
    baseUri: Uri.parse(
      const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:8080',
      ),
    ),
  );
}

class AplikasiDompetKos extends StatelessWidget {
  const AplikasiDompetKos({super.key});

  @override
  Widget build(BuildContext context) {
    final db = BantuanDatabase.instance;

    return MultiProvider(
      providers: [
        Provider<LayananAuth>(create: (_) => LayananAuth()),
        Provider<RepositoryProfil>(create: (_) => RepositoryProfilLokal()),
        Provider<LayananNotifikasi>(
          create: (_) => LayananNotifikasi(),
          lazy: false,
        ),
        Provider<RepositoryKategori>(
          create: (_) => RepositoryKategoriSqlite(db),
        ),
        Provider<RepositoryPeriodeBudget>(
          create: (_) => RepositoryPeriodeBudgetSqlite(db),
        ),
        Provider<RepositoryTransaksi>(
          create: (_) => pilihRepositoriTransaksi(db),
          dispose: (_, repository) {
            if (repository is RepositoryTransaksiApi) repository.tutup();
          },
        ),
        ChangeNotifierProvider<ProviderAuth>(
          create: (context) => ProviderAuth(context.read<LayananAuth>()),
        ),
        ChangeNotifierProvider<ProviderOnboarding>(
          create: (context) => ProviderOnboarding(
            context.read<RepositoryKategori>(),
            context.read<RepositoryPeriodeBudget>(),
          ),
        ),
        ChangeNotifierProvider<ProviderTransaksi>(
          create: (context) => ProviderTransaksi(
            context.read<RepositoryKategori>(),
            context.read<RepositoryTransaksi>(),
            repositoryPeriode: context.read<RepositoryPeriodeBudget>(),
            notifikasi: context.read<LayananNotifikasi>(),
          ),
        ),
        ChangeNotifierProvider<ProviderPengaturan>(
          create: (context) => ProviderPengaturan(
            context.read<RepositoryKategori>(),
            context.read<RepositoryTransaksi>(),
            context.read<LayananNotifikasi>(),
          ),
        ),
        ChangeNotifierProvider<ProviderProfil>(
          create: (context) => ProviderProfil(context.read<RepositoryProfil>()),
        ),
        ChangeNotifierProvider<ProviderKategori>(
          create: (context) =>
              ProviderKategori(context.read<RepositoryKategori>()),
        ),
      ],
      child: MaterialApp(
        title: 'DompetKos',
        debugShowCheckedModeBanner: false,
        theme: Tema.terang,
        darkTheme: Tema.gelap,
        themeMode: ThemeMode.system,
        initialRoute: RuteAplikasi.gerbang,
        routes: RuteAplikasi.rute,
      ),
    );
  }
}
