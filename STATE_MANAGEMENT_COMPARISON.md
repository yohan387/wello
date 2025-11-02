# State Management - Comparaison & Recommandation

## Problèmes avec ChangeNotifier (Actuel)

### ❌ Inconvénients

1. **Performance** : Notifie tous les listeners même si une seule propriété change
2. **Pas de time-travel debugging** : Impossible de revenir en arrière dans les états
3. **Pas de traçabilité** : Difficile de savoir quel événement a causé quel changement d'état
4. **Tests complexes** : Besoin de mocker les listeners
5. **Pas de gestion d'événements ponctuels** : Tout passe par l'état (ex: navigation, snackbar)
6. **Boilerplate** : Beaucoup de code répétitif
7. **Pas thread-safe** : Peut causer des bugs si modifié depuis plusieurs threads

```dart
// ❌ Problème : Notifie tout le monde même pour un changement minime
class WalletController extends ChangeNotifier {
  Wallet? _wallet;
  bool _isLoading = false;
  String? _error;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // ⚠️ Reconstruit TOUT le widget tree
  }

  void setWallet(Wallet wallet) {
    _wallet = wallet;
    notifyListeners(); // ⚠️ Encore une reconstruction complète
  }
}
```

---

## 🏆 Recommandation : **Bloc (flutter_bloc)**

### Pourquoi Bloc ?

✅ **Déjà dans vos dépendances** : `bloc: ^9.0.1` et `flutter_bloc: ^9.1.1`
✅ **Pattern établi** : Architecture claire (Event → Bloc → State)
✅ **Performance** : Rebuilds optimisés avec Equatable
✅ **Time-travel debugging** : Avec Bloc Observer
✅ **Testable** : Tests unitaires simples avec blocTest
✅ **Événements ponctuels** : Séparation état vs événements ponctuels
✅ **Thread-safe** : Gestion automatique de la concurrence
✅ **Scalable** : Utilisé dans grandes applications

### Architecture avec Bloc

```
UI Event → Bloc → Use Case → Repository → Data Source
    ↓        ↓
  Widget ← State
```

**Séparation claire :**
- **Events** : Actions utilisateur (ex: `LoadWallet`, `RefreshWallet`)
- **States** : États de l'UI (ex: `WalletLoading`, `WalletLoaded`)
- **Bloc** : Transforme Events en States via UseCases

---

## 📊 Comparaison Détaillée

| Critère | ChangeNotifier | Bloc | Riverpod | GetX |
|---------|---------------|------|----------|------|
| **Performance** | ⚠️ Moyen | ✅ Excellent | ✅ Excellent | ✅ Excellent |
| **Courbe d'apprentissage** | ✅ Facile | ⚠️ Moyen | ⚠️ Moyen | ✅ Facile |
| **Boilerplate** | ⚠️ Moyen | ❌ Élevé | ✅ Faible | ✅ Faible |
| **Testabilité** | ⚠️ Moyen | ✅ Excellent | ✅ Excellent | ⚠️ Moyen |
| **Debugging** | ❌ Limité | ✅ Excellent | ✅ Bon | ⚠️ Moyen |
| **Async/Stream** | ❌ Manuel | ✅ Natif | ✅ Natif | ✅ Natif |
| **Time-travel** | ❌ Non | ✅ Oui | ❌ Non | ❌ Non |
| **Thread-safe** | ❌ Non | ✅ Oui | ✅ Oui | ✅ Oui |
| **Événements ponctuels** | ❌ Non | ✅ Oui | ✅ Oui | ✅ Oui |
| **Code generation** | ❌ Non | ❌ Non | ✅ Optionnel | ❌ Non |
| **DI integration** | ⚠️ Manuel | ✅ Via GetIt | ✅ Natif | ✅ Natif |
| **Documentation** | ✅ Bonne | ✅ Excellente | ✅ Bonne | ✅ Bonne |
| **Communauté** | ✅ Large | ✅ Large | ✅ Croissante | ✅ Large |
| **Maintenance** | ✅ Stable | ✅ Active | ✅ Active | ⚠️ Controversé |

---

## 🎯 Implémentation Recommandée : **Bloc**

### Structure avec Bloc

```dart
// 1. EVENTS (Actions utilisateur)
// lib/src/features/wallet/presentation/bloc/wallet_event.dart
abstract class WalletEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadWallet extends WalletEvent {
  final bool forceRefresh;
  LoadWallet({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

class RefreshWallet extends WalletEvent {}

// 2. STATES (États UI)
// lib/src/features/wallet/presentation/bloc/wallet_state.dart
abstract class WalletState extends Equatable {
  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final Wallet wallet;

  WalletLoaded(this.wallet);

  @override
  List<Object?> get props => [wallet];
}

class WalletError extends WalletState {
  final String message;

  WalletError(this.message);

  @override
  List<Object?> get props => [message];
}

// 3. BLOC (Logique de transformation)
// lib/src/features/wallet/presentation/bloc/wallet_bloc.dart
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWalletBalanceUseCase _getBalance;
  final RefreshWalletUseCase _refreshWallet;

  WalletBloc({
    required GetWalletBalanceUseCase getBalance,
    required RefreshWalletUseCase refreshWallet,
  })  : _getBalance = getBalance,
        _refreshWallet = refreshWallet,
        super(WalletInitial()) {
    // Enregistrer les handlers
    on<LoadWallet>(_onLoadWallet);
    on<RefreshWallet>(_onRefreshWallet);
  }

  Future<void> _onLoadWallet(
    LoadWallet event,
    Emitter<WalletState> emit,
  ) async {
    emit(WalletLoading());

    final result = await _getBalance(forceRefresh: event.forceRefresh);

    result.fold(
      (failure) => emit(WalletError(failure.userMessage)),
      (wallet) => emit(WalletLoaded(wallet)),
    );
  }

  Future<void> _onRefreshWallet(
    RefreshWallet event,
    Emitter<WalletState> emit,
  ) async {
    // Garder l'ancien état pendant le refresh
    final currentState = state;

    final result = await _refreshWallet();

    result.fold(
      (failure) {
        // Retourner à l'ancien état en cas d'erreur
        if (currentState is WalletLoaded) {
          emit(currentState);
        } else {
          emit(WalletError(failure.userMessage));
        }
      },
      (wallet) => emit(WalletLoaded(wallet)),
    );
  }
}

// 4. UI (Utilisation)
// lib/src/features/wallet/presentation/screens/wallet_screen.dart
class WalletScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<WalletBloc>()..add(LoadWallet()),
      child: Scaffold(
        appBar: AppBar(title: Text('Mon Portefeuille')),
        body: BlocBuilder<WalletBloc, WalletState>(
          builder: (context, state) {
            if (state is WalletLoading) {
              return Center(child: CircularProgressIndicator());
            }

            if (state is WalletError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    ElevatedButton(
                      onPressed: () => context.read<WalletBloc>().add(LoadWallet()),
                      child: Text('Réessayer'),
                    ),
                  ],
                ),
              );
            }

            if (state is WalletLoaded) {
              return Column(
                children: [
                  Text('Solde: ${state.wallet.balance}'),
                  ElevatedButton(
                    onPressed: () => context.read<WalletBloc>().add(RefreshWallet()),
                    child: Text('Rafraîchir'),
                  ),
                ],
              );
            }

            return SizedBox();
          },
        ),
      ),
    );
  }
}
```

### Optimisations avec BlocSelector

```dart
// ✅ Ne rebuild que si le solde change (pas tout le widget)
BlocSelector<WalletBloc, WalletState, double?>(
  selector: (state) {
    if (state is WalletLoaded) return state.wallet.balance;
    return null;
  },
  builder: (context, balance) {
    if (balance == null) return SizedBox();
    return Text('${balance.toStringAsFixed(2)} FCFA');
  },
)
```

### Gestion des événements ponctuels (Navigation, Snackbar)

```dart
// BlocListener pour événements ponctuels
BlocListener<TransactionBloc, TransactionState>(
  listener: (context, state) {
    if (state is TransactionSuccess) {
      // Navigation
      Navigator.pop(context);

      // Snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transaction réussie')),
      );
    }

    if (state is TransactionError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message), backgroundColor: Colors.red),
      );
    }
  },
  child: BlocBuilder<TransactionBloc, TransactionState>(
    builder: (context, state) {
      // UI normale
    },
  ),
)

// Ou combiner avec BlocConsumer
BlocConsumer<TransactionBloc, TransactionState>(
  listener: (context, state) {
    // Événements ponctuels
  },
  builder: (context, state) {
    // UI
  },
)
```

---

## 🔧 Migration ChangeNotifier → Bloc

### Exemple: WalletController → WalletBloc

**Avant (ChangeNotifier):**
```dart
class WalletController extends ChangeNotifier {
  final GetWalletBalanceUseCase _getBalance;

  WalletState _state = WalletInitial();
  WalletState get state => _state;

  Future<void> loadBalance() async {
    _state = WalletLoading();
    notifyListeners();

    final result = await _getBalance();

    result.fold(
      (failure) => _state = WalletError(failure.message),
      (wallet) => _state = WalletLoaded(wallet),
    );
    notifyListeners();
  }
}

// UI
ListenableBuilder(
  listenable: controller,
  builder: (context, _) {
    final state = controller.state;
    // ...
  },
)
```

**Après (Bloc):**
```dart
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWalletBalanceUseCase _getBalance;

  WalletBloc({required GetWalletBalanceUseCase getBalance})
      : _getBalance = getBalance,
        super(WalletInitial()) {
    on<LoadWallet>(_onLoadWallet);
  }

  Future<void> _onLoadWallet(
    LoadWallet event,
    Emitter<WalletState> emit,
  ) async {
    emit(WalletLoading());

    final result = await _getBalance();

    result.fold(
      (failure) => emit(WalletError(failure.message)),
      (wallet) => emit(WalletLoaded(wallet)),
    );
  }
}

// UI
BlocBuilder<WalletBloc, WalletState>(
  builder: (context, state) {
    // ...
  },
)
```

### Étapes de Migration

1. **Créer les Events**
```dart
abstract class WalletEvent {}
class LoadWallet extends WalletEvent {}
class RefreshWallet extends WalletEvent {}
```

2. **Réutiliser les States existants** (ou créer nouveaux avec Equatable)
```dart
abstract class WalletState extends Equatable {}
class WalletInitial extends WalletState {}
class WalletLoading extends WalletState {}
// ...
```

3. **Créer le Bloc**
```dart
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  // Transformer méthodes du controller en event handlers
}
```

4. **Mettre à jour DI**
```dart
// Avant
sl.registerFactory(() => WalletController(...));

// Après
sl.registerFactory(() => WalletBloc(...));
```

5. **Mettre à jour UI**
```dart
// Avant
final controller = sl<WalletController>();
ListenableBuilder(listenable: controller, ...)

// Après
BlocProvider(
  create: (context) => sl<WalletBloc>(),
  child: BlocBuilder<WalletBloc, WalletState>(...),
)
```

---

## 🏗️ Structure Complète avec Bloc

```
lib/src/features/wallet/
├── presentation/
│   ├── bloc/
│   │   ├── wallet_bloc.dart       # Logique de transformation
│   │   ├── wallet_event.dart      # Actions utilisateur
│   │   └── wallet_state.dart      # États UI
│   ├── screens/
│   │   └── wallet_screen.dart     # UI avec BlocBuilder
│   └── widgets/
│       └── wallet_balance_widget.dart
├── domain/
│   ├── entities/
│   ├── usecases/
│   └── repositories/
├── data/
│   ├── repositories/
│   ├── datasources/
│   └── models/
└── di/
    └── wallet_injection.dart
```

---

## 🧪 Tests avec Bloc

### Test unitaire simple avec blocTest

```dart
// test/features/wallet/presentation/bloc/wallet_bloc_test.dart
import 'package:bloc_test/bloc_test.dart';

void main() {
  late WalletBloc bloc;
  late MockGetWalletBalanceUseCase mockGetBalance;

  setUp(() {
    mockGetBalance = MockGetWalletBalanceUseCase();
    bloc = WalletBloc(getBalance: mockGetBalance);
  });

  tearDown(() {
    bloc.close();
  });

  group('LoadWallet', () {
    final wallet = Wallet(id: '1', balance: 1000.0, currency: 'FCFA');

    blocTest<WalletBloc, WalletState>(
      'emits [WalletLoading, WalletLoaded] when successful',
      build: () {
        when(() => mockGetBalance(forceRefresh: any(named: 'forceRefresh')))
            .thenAnswer((_) async => Right(wallet));
        return bloc;
      },
      act: (bloc) => bloc.add(LoadWallet()),
      expect: () => [
        WalletLoading(),
        WalletLoaded(wallet),
      ],
      verify: (_) {
        verify(() => mockGetBalance(forceRefresh: false)).called(1);
      },
    );

    blocTest<WalletBloc, WalletState>(
      'emits [WalletLoading, WalletError] when fails',
      build: () {
        when(() => mockGetBalance(forceRefresh: any(named: 'forceRefresh')))
            .thenAnswer((_) async => Left(NetworkFailure('No internet')));
        return bloc;
      },
      act: (bloc) => bloc.add(LoadWallet()),
      expect: () => [
        WalletLoading(),
        WalletError('No internet'),
      ],
    );
  });
}
```

**Avantage :** Tests déclaratifs et lisibles !

---

## 🎨 Debugging avec Bloc Observer

```dart
// lib/src/shared/bloc/app_bloc_observer.dart
class AppBlocObserver extends BlocObserver {
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    print('🟢 Bloc créé: ${bloc.runtimeType}');
  }

  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    print('📥 Event: $event dans ${bloc.runtimeType}');
  }

  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    print('🔄 Transition: ${transition.currentState} → ${transition.nextState}');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    print('❌ Erreur dans ${bloc.runtimeType}: $error');
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    print('🔴 Bloc fermé: ${bloc.runtimeType}');
  }
}

// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Activer le Bloc Observer
  Bloc.observer = AppBlocObserver();

  await WellooSdk.init();
  runApp(MainApp());
}
```

**Console output:**
```
🟢 Bloc créé: WalletBloc
📥 Event: LoadWallet dans WalletBloc
🔄 Transition: WalletInitial → WalletLoading
🔄 Transition: WalletLoading → WalletLoaded(balance: 1000.0)
```

---

## 📦 Alternatives à Considérer

### Option 2: **Riverpod** (Si vous voulez éviter le boilerplate)

**Avantages:**
- ✅ Moins de boilerplate que Bloc
- ✅ Compile-time safety
- ✅ Auto-dispose des ressources
- ✅ Provider natif (pas besoin GetIt)
- ✅ DevTools intégré

**Inconvénients:**
- ⚠️ Nouvelle courbe d'apprentissage
- ⚠️ Remplacement complet de GetIt
- ⚠️ Migration plus complexe

```dart
// Exemple avec Riverpod
final walletProvider = StateNotifierProvider<WalletNotifier, WalletState>((ref) {
  return WalletNotifier(
    getBalance: ref.read(getBalanceUseCaseProvider),
  );
});

class WalletNotifier extends StateNotifier<WalletState> {
  final GetWalletBalanceUseCase _getBalance;

  WalletNotifier({required GetWalletBalanceUseCase getBalance})
      : _getBalance = getBalance,
        super(WalletInitial());

  Future<void> loadBalance() async {
    state = WalletLoading();

    final result = await _getBalance();

    state = result.fold(
      (failure) => WalletError(failure.message),
      (wallet) => WalletLoaded(wallet),
    );
  }
}

// UI
Consumer(
  builder: (context, ref, child) {
    final state = ref.watch(walletProvider);
    // ...
  },
)
```

### Option 3: **GetX** (Simple mais controversé)

**Avantages:**
- ✅ Très peu de boilerplate
- ✅ DI intégré
- ✅ Reactive programming

**Inconvénients:**
- ❌ "Magic" (difficile à débugger)
- ❌ Maintenance incertaine
- ❌ Anti-patterns encouragés
- ❌ Tests plus difficiles

**Non recommandé pour ce projet.**

---

## 🎯 Recommandation Finale : **Bloc**

### Pourquoi choisir Bloc ?

1. **Déjà présent** dans `pubspec.yaml`
2. **Architecture claire** : Events → Bloc → States
3. **Testabilité excellente** avec `bloc_test`
4. **Time-travel debugging** pour tracer les bugs
5. **Performance optimisée** avec rebuilds ciblés
6. **Compatible GetIt** : pas besoin de tout refactoriser le DI
7. **Documentation et communauté solides**
8. **Scalable** : utilisé dans grandes apps (ex: Very Good Ventures)

### Migration progressive

Vous pouvez migrer **feature par feature** :

1. **Phase 1** : Commencer par Wallet (simple)
2. **Phase 2** : Authentication
3. **Phase 3** : Transactions (plus complexe)
4. **Phase 4** : Contacts

Pas besoin de tout refaire d'un coup !

---

## 📚 Ressources

- **Bloc Documentation** : https://bloclibrary.dev
- **Bloc Tutorial** : https://bloclibrary.dev/#/fluttertodostutorial
- **bloc_test Package** : https://pub.dev/packages/bloc_test
- **Very Good Ventures** : https://verygood.ventures (experts Bloc)

---

## Résumé

| Critère | ChangeNotifier | Bloc (Recommandé) |
|---------|---------------|-------------------|
| Performance | ⚠️ Moyen | ✅ Excellent |
| Debugging | ❌ Limité | ✅ Excellent (time-travel) |
| Tests | ⚠️ Complexe | ✅ Simple (blocTest) |
| Boilerplate | ⚠️ Moyen | ⚠️ Moyen |
| Thread-safe | ❌ Non | ✅ Oui |
| Événements ponctuels | ❌ Non | ✅ Oui (BlocListener) |
| Déjà installé | ✅ Oui (Flutter) | ✅ Oui (dans pubspec) |

**Décision : Migrer vers Bloc progressivement, feature par feature.**
