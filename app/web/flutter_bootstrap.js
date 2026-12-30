{{flutter_js}}
{{flutter_build_config}}
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: new URL('/fallback-fonts/', window.location.href).href,
    wasmAllowList: { webkit: true },
  },
});
