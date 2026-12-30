library;

export 'credential_store_io.dart'
    if (dart.library.js_interop) 'credential_store_web.dart'
    show platformCredentialStore;
