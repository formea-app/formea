library;

export 'platform_storage_stub.dart'
    if (dart.library.io) 'io_storage_fs.dart'
    if (dart.library.js_interop) 'web_storage_fs.dart'
    show platformStorageFs;
