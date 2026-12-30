library;

import 'credential_store.dart';

CredentialStore platformCredentialStore() => const KeychainCredentialStore();
