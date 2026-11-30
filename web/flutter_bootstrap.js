{{flutter_js}}
{{flutter_build_config}}

const serviceWorkerVersion = {{flutter_service_worker_version}};

// Every release requests a distinct script URL, even under an older worker.
for (const build of _flutter.buildConfig.builds) {
  if (build.mainJsPath) {
    build.mainJsPath += '?v=' + serviceWorkerVersion;
  }
}

_flutter.loader.load({
  serviceWorkerSettings: { serviceWorkerVersion },
});
