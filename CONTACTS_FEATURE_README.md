# Feature Gestion des Contacts - Documentation

## Vue d'ensemble

Cette feature permet aux utilisateurs de sélectionner des contacts depuis leur appareil pour les transferts. Elle inclut :
- Récupération des contacts depuis l'appareil
- Validation des numéros de téléphone selon les critères définis
- Vérification du statut Wello (inscrit ou non)
- Interface de sélection multiple avec recherche
- Gestion des permissions
- Cache local pour les performances

## Architecture Clean

```
lib/src/
├── shared/entities/
│   └── contact.dart                    # Entité Contact (domain)
├── models/
│   └── contact_model.dart              # Modèle de données avec sérialisation JSON
├── services/
│   ├── contact_repository.dart         # Interface du repository
│   ├── contact_repository_impl.dart    # Implémentation du repository
│   ├── contact_service_factory.dart    # Factory pour créer les dépendances
│   └── usecases/
│       ├── get_contacts_usecase.dart   # Use case: récupérer les contacts
│       ├── request_permission_usecase.dart  # Use case: demander permission
│       └── search_contacts_usecase.dart     # Use case: rechercher contacts
├── infrastructure/
│   ├── contact_local_datasource.dart   # Source de données locale (appareil + cache)
│   └── contact_remote_datasource.dart  # Source de données distante (backend API)
├── controllers/
│   └── contact_controller.dart         # Controller avec ChangeNotifier
└── views/
    ├── screens/
    │   └── contact_selection_bottomsheet.dart  # Bottom sheet de sélection
    └── widgets/
        ├── contact_list_item.dart      # Item de liste de contact
        ├── contact_search_bar.dart     # Barre de recherche
        └── contact_selector_button.dart # Bouton pour ouvrir la sélection

```

## Modèle de données

### Contact Entity

```dart
class Contact {
  final String phoneNumber;      // Identifiant unique
  final String firstName;
  final String lastName;
  final bool isWelloUser;        // Statut: inscrit sur Wello ou pas
  final String? providerCode;

  String get displayName;        // Nom complet
  String get initials;           // Initiales pour l'avatar
}
```

## Validation des numéros

Les numéros de téléphone sont validés selon `kCriteriaList` défini dans `constants.dart` :
- **Côte d'Ivoire** : Code +225, préfixes 01/05/07, longueur 10
- **Sans code pays** : Préfixes 01/05/07, longueur 8

Les numéros sont normalisés (suppression des espaces, tirets, parenthèses) et seuls les contacts avec des numéros valides sont affichés.

## Installation des permissions

### Android (`android/app/src/main/AndroidManifest.xml`)

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Permission pour lire les contacts -->
    <uses-permission android:name="android.permission.READ_CONTACTS"/>

    <application>
        ...
    </application>
</manifest>
```

### iOS (`ios/Runner/Info.plist`)

```xml
<dict>
    ...
    <key>NSContactsUsageDescription</key>
    <string>Cette application a besoin d'accéder à vos contacts pour vous permettre de sélectionner des destinataires pour vos transferts.</string>
</dict>
```

## Utilisation

### Option 1 : Utiliser le widget ContactSelectorButton (Recommandé)

Le plus simple pour intégrer la sélection de contacts :

```dart
import 'package:welloo_sdk/src/views/widgets/contact_selector_button.dart';
import 'package:welloo_sdk/src/shared/entities/contact.dart';

class TransferScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Autres champs du formulaire...

        ContactSelectorButton(
          buttonText: 'Sélectionner des destinataires',
          onContactsSelected: (Set<Contact> contacts) {
            // Faire quelque chose avec les contacts sélectionnés
            print('${contacts.length} contacts sélectionnés');

            for (final contact in contacts) {
              print('${contact.displayName}: ${contact.phoneNumber}');
              print('Est un utilisateur Wello: ${contact.isWelloUser}');
            }
          },
        ),
      ],
    );
  }
}
```

### Option 2 : Utilisation manuelle du BottomSheet

Pour plus de contrôle :

```dart
import 'package:welloo_sdk/src/controllers/contact_controller.dart';
import 'package:welloo_sdk/src/services/contact_service_factory.dart';
import 'package:welloo_sdk/src/views/screens/contact_selection_bottomsheet.dart';

class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  late final ContactController _contactController;

  @override
  void initState() {
    super.initState();
    _contactController = ContactServiceFactory.getController();
  }

  Future<void> _selectContacts() async {
    final selectedContacts = await ContactSelectionBottomSheet.show(
      context: context,
      controller: _contactController,
    );

    if (selectedContacts != null && selectedContacts.isNotEmpty) {
      print('${selectedContacts.length} contacts sélectionnés');

      // Traiter les contacts sélectionnés
      for (final contact in selectedContacts) {
        print('${contact.displayName}: ${contact.phoneNumber}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _selectContacts,
      child: Text('Sélectionner des contacts'),
    );
  }
}
```

### Option 3 : Utilisation directe du Controller

Pour une intégration personnalisée :

```dart
import 'package:welloo_sdk/src/controllers/contact_controller.dart';
import 'package:welloo_sdk/src/services/contact_service_factory.dart';

class ContactsPage extends StatefulWidget {
  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  late final ContactController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ContactServiceFactory.getController();
    _controller.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final state = _controller.state;

        if (state is ContactLoading) {
          return CircularProgressIndicator();
        } else if (state is ContactLoaded) {
          return ListView.builder(
            itemCount: state.filteredContacts.length,
            itemBuilder: (context, index) {
              final contact = state.filteredContacts[index];
              return ListTile(
                title: Text(contact.displayName),
                subtitle: Text(contact.phoneNumber),
                trailing: contact.isWelloUser
                    ? Chip(label: Text('Wello'))
                    : null,
                onTap: () => _controller.toggleSelection(contact),
              );
            },
          );
        }

        return SizedBox();
      },
    );
  }
}
```

## États du Controller

Le `ContactController` utilise différents états :

- `ContactInitial` : État initial
- `ContactLoading` : Chargement en cours
- `ContactPermissionDenied` : Permission refusée
- `ContactLoaded` : Contacts chargés avec succès
- `ContactError` : Erreur lors du chargement

## Fonctionnalités du Controller

```dart
// Initialiser et charger les contacts
await controller.initialize();

// Rafraîchir depuis l'appareil
await controller.loadContacts(forceRefresh: true);

// Rechercher des contacts
controller.search('Jean');

// Sélectionner/désélectionner un contact
controller.toggleSelection(contact);

// Sélectionner tous les contacts visibles
controller.selectAll();

// Désélectionner tous les contacts
controller.deselectAll();

// Vérifier si un contact est sélectionné
bool selected = controller.isSelected(contact);

// Obtenir le nombre de contacts sélectionnés
int count = controller.selectedCount;

// Obtenir les contacts sélectionnés
Set<Contact> selected = controller.selectedContacts;
```

## Backend API (À implémenter)

Actuellement, le backend est simulé. Pour l'intégrer :

1. Modifier `contact_remote_datasource.dart`
2. Implémenter l'appel à votre endpoint API
3. Exemple d'endpoint attendu :

```
POST /contacts/check
Content-Type: application/json

{
  "phoneNumbers": ["+2250123456789", "+2250567891234"]
}

Response:
{
  "welloUsers": ["+2250123456789"]
}
```

## Cache

Les contacts sont automatiquement mis en cache localement avec `SharedPreferences` pour :
- Améliorer les performances
- Réduire les appels au backend
- Permettre un fonctionnement hors ligne

Le cache est mis à jour après chaque synchronisation avec le backend.

## Tests

Pour tester la feature :

1. Lancez l'application sur un appareil/émulateur avec des contacts
2. Cliquez sur "Sélectionner des contacts"
3. Si c'est la première fois, autorisez l'accès aux contacts
4. Recherchez et sélectionnez des contacts
5. Validez votre sélection

## Notes importantes

- Les contacts sont dédupliqués par numéro de téléphone
- Si un contact a plusieurs numéros, il apparaît plusieurs fois avec le même nom
- Seuls les numéros valides selon `kCriteriaList` sont affichés
- Le statut "Wello user" est mis à jour via l'API backend

## Prochaines étapes

1. Implémenter l'endpoint backend `/contacts/check`
2. Intégrer la sélection de contacts dans la feature Transfert
3. Tester sur différents appareils (Android/iOS)
4. Ajouter des tests unitaires et d'intégration

## Support

Pour toute question ou problème, référez-vous à la documentation principale du SDK Welloo.
