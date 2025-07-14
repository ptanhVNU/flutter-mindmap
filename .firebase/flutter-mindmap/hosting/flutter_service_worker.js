'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"flutter_bootstrap.js": "38a7b46217e12b4e45e5d9ce9dd86455",
"version.json": "ff966ab969ba381b900e61629bfb9789",
"index.html": "52351d39bd632690a5775324fbe032b5",
"/": "52351d39bd632690a5775324fbe032b5",
"test/widget_test.dart": "c6ee72e9f2df73604800a750dd94619d",
".firebase/flutter-mindmap/hosting/flutter_bootstrap.js": "170081991968449c1f7f5c420e39cae4",
".firebase/flutter-mindmap/hosting/version.json": "1ce7ca95fc7f8c062d92a34b3a1e5bb9",
".firebase/flutter-mindmap/hosting/index.html": "f45b2c23dba0903989cc4337d0fe0d70",
".firebase/flutter-mindmap/hosting/main.dart.js": "e5b681bf1ab5dc3ab75e7214788117f5",
".firebase/flutter-mindmap/hosting/flutter.js": "83d881c1dbb6d6bcd6b42e274605b69c",
".firebase/flutter-mindmap/hosting/favicon.png": "5dcef449791fa27946b3d35ad8803796",
".firebase/flutter-mindmap/hosting/icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
".firebase/flutter-mindmap/hosting/icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
".firebase/flutter-mindmap/hosting/icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
".firebase/flutter-mindmap/hosting/icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
".firebase/flutter-mindmap/hosting/manifest.json": "ff3ee00b9514576945d04caf7b6836a6",
".firebase/flutter-mindmap/hosting/assets/AssetManifest.json": "2efbb41d7877d10aac9d091f58ccd7b9",
".firebase/flutter-mindmap/hosting/assets/NOTICES": "c2d43e32437337f7034c9b579a1ef777",
".firebase/flutter-mindmap/hosting/assets/FontManifest.json": "dc3d03800ccca4601324923c0b1d6d57",
".firebase/flutter-mindmap/hosting/assets/AssetManifest.bin.json": "69a99f98c8b1fb8111c5fb961769fcd8",
".firebase/flutter-mindmap/hosting/assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
".firebase/flutter-mindmap/hosting/assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
".firebase/flutter-mindmap/hosting/assets/AssetManifest.bin": "693635b5258fe5f1cda720cf224f158c",
".firebase/flutter-mindmap/hosting/assets/fonts/MaterialIcons-Regular.otf": "deea0f5dba93813bade5621aec9b6b13",
".firebase/flutter-mindmap/hosting/canvaskit/skwasm.js": "ea559890a088fe28b4ddf70e17e60052",
".firebase/flutter-mindmap/hosting/canvaskit/skwasm.js.symbols": "e72c79950c8a8483d826a7f0560573a1",
".firebase/flutter-mindmap/hosting/canvaskit/canvaskit.js.symbols": "bdcd3835edf8586b6d6edfce8749fb77",
".firebase/flutter-mindmap/hosting/canvaskit/skwasm.wasm": "39dd80367a4e71582d234948adc521c0",
".firebase/flutter-mindmap/hosting/canvaskit/chromium/canvaskit.js.symbols": "b61b5f4673c9698029fa0a746a9ad581",
".firebase/flutter-mindmap/hosting/canvaskit/chromium/canvaskit.js": "8191e843020c832c9cf8852a4b909d4c",
".firebase/flutter-mindmap/hosting/canvaskit/chromium/canvaskit.wasm": "f504de372e31c8031018a9ec0a9ef5f0",
".firebase/flutter-mindmap/hosting/canvaskit/canvaskit.js": "728b2d477d9b8c14593d4f9b82b484f3",
".firebase/flutter-mindmap/hosting/canvaskit/canvaskit.wasm": "7a3f4ae7d65fc1de6a6e7ddd3224bc93",
".firebase/hosting.LmZpcmViYXNlL2ZsdXR0ZXItbWluZG1hcC9ob3N0aW5n.cache": "d3383103707daa86f9581e4e108ad730",
"main.dart.js": "1afdef5a14da33cbb5916e03107f5735",
"web/index.html": "fb6ceff904493daf9034a63879924ff3",
"web/favicon.png": "5dcef449791fa27946b3d35ad8803796",
"web/icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"web/icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"web/icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"web/icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"web/manifest.json": "ff3ee00b9514576945d04caf7b6836a6",
"pubspec.lock": "92e81685849208705a95511bf04e9865",
"flutter.js": "83d881c1dbb6d6bcd6b42e274605b69c",
"README.md": "92be6fa354aeed2ed9a2dadbd53e927a",
"favicon.png": "5dcef449791fa27946b3d35ad8803796",
"pubspec.yaml": "e949c80cced2be5141dee698b7564c0e",
"icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"manifest.json": "0867c3e13649ac4d06fe34b7b3ddce08",
"lib/main.dart": "b12d538b66b0642bd7711458f9599abe",
"flutter_mindmap.iml": "731a1a3080009db8d4572ef3fb1679c3",
"firebase.json": "fec498e224653f840f3a2145d19804c4",
"analysis_options.yaml": "66d03d7647c8e438164feaf5b922d44a",
"build/web/flutter_bootstrap.js": "ad1195360fa7c72cc2c0c07accd918b0",
"build/web/version.json": "1ce7ca95fc7f8c062d92a34b3a1e5bb9",
"build/web/index.html": "f45b2c23dba0903989cc4337d0fe0d70",
"build/web/main.dart.js": "e5b681bf1ab5dc3ab75e7214788117f5",
"build/web/flutter.js": "83d881c1dbb6d6bcd6b42e274605b69c",
"build/web/favicon.png": "5dcef449791fa27946b3d35ad8803796",
"build/web/icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"build/web/icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"build/web/icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"build/web/icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"build/web/manifest.json": "ff3ee00b9514576945d04caf7b6836a6",
"build/web/assets/AssetManifest.json": "2efbb41d7877d10aac9d091f58ccd7b9",
"build/web/assets/NOTICES": "c2d43e32437337f7034c9b579a1ef777",
"build/web/assets/FontManifest.json": "dc3d03800ccca4601324923c0b1d6d57",
"build/web/assets/AssetManifest.bin.json": "69a99f98c8b1fb8111c5fb961769fcd8",
"build/web/assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"build/web/assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"build/web/assets/AssetManifest.bin": "693635b5258fe5f1cda720cf224f158c",
"build/web/assets/fonts/MaterialIcons-Regular.otf": "deea0f5dba93813bade5621aec9b6b13",
"build/web/canvaskit/skwasm.js": "ea559890a088fe28b4ddf70e17e60052",
"build/web/canvaskit/skwasm.js.symbols": "e72c79950c8a8483d826a7f0560573a1",
"build/web/canvaskit/canvaskit.js.symbols": "bdcd3835edf8586b6d6edfce8749fb77",
"build/web/canvaskit/skwasm.wasm": "39dd80367a4e71582d234948adc521c0",
"build/web/canvaskit/chromium/canvaskit.js.symbols": "b61b5f4673c9698029fa0a746a9ad581",
"build/web/canvaskit/chromium/canvaskit.js": "8191e843020c832c9cf8852a4b909d4c",
"build/web/canvaskit/chromium/canvaskit.wasm": "f504de372e31c8031018a9ec0a9ef5f0",
"build/web/canvaskit/canvaskit.js": "728b2d477d9b8c14593d4f9b82b484f3",
"build/web/canvaskit/canvaskit.wasm": "7a3f4ae7d65fc1de6a6e7ddd3224bc93",
".dart_tool/package_config.json": "79326cf78e5022b86ec41d8fdbae6aca",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/web_service_worker.stamp": "c6b97c3fdbe1d50af48bde3879a87624",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/dart2js.d": "c8b5d7ae9d17b95540265df6a0bc524b",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/gen_localizations.stamp": "436d2f2faeb7041740ee3f49a985d62a",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/web_static_assets.stamp": "98565ebae2fd518155a5819d08bb2fb5",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/main.dart.js.deps": "ea9ccc9f1e55d998708014b58522d583",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/main.dart.js": "e5b681bf1ab5dc3ab75e7214788117f5",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/app.dill": "fc34205602dd707c0526acc0712bd187",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/outputs.json": "10d5e7844157ff6907f3d4d4d67d41c4",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/web_templated_files.stamp": "b35b761e84cdf9f41637fa94ee36f123",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/web_release_bundle.stamp": "d8a3410b268ecbcc86db9abddefe3865",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/flutter_assets.d": "95d2621b0f3b5a52ac06edf3ecf90867",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/main.dart": "fd9077da4d2897a583b6b640eb7f508b",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/dart2js.stamp": "db335d6615a9ff8ea7712a0c5f4ad95d",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/service_worker.d": "971dc919f271ac38367e163cf8aa0645",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/web_resources.d": "ca51355364b61ecfd8c78cf356653bed",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/web_plugin_registrant.dart": "7ed35bc85b7658d113371ffc24d07117",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/app.dill.deps": "62532bed83ddbb8a21d445c06ffaa056",
".dart_tool/flutter_build/bb009e4826fc41e21c6aa3c65178663e/web_entrypoint.stamp": "889e092bd9d35d92276357683e388264",
".dart_tool/package_graph.json": "f18e02604969e31f7b5dcc4366a88268",
".dart_tool/dartpad/web_plugin_registrant.dart": "7ed35bc85b7658d113371ffc24d07117",
".dart_tool/package_config_subset": "dd8a2aa05f46f5238227b2403d9637b5",
".dart_tool/version": "b2ee3222f16f1b415ebe8800cfddd021",
"assets/AssetManifest.json": "99914b932bd37a50b983c5e7c90ae93b",
"assets/NOTICES": "e95af83e4b606612b55e9eb0e261bc0e",
"assets/FontManifest.json": "7b2a36307916a9721811788013e65289",
"assets/AssetManifest.bin.json": "a1fee2517bf598633e2f67fcf3e26c94",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/AssetManifest.bin": "0b0a3415aad49b6e9bf965ff578614f9",
"assets/fonts/MaterialIcons-Regular.otf": "ead273f1b6353cab367cef9004685bd7",
"canvaskit/skwasm.js": "ea559890a088fe28b4ddf70e17e60052",
"canvaskit/skwasm.js.symbols": "e72c79950c8a8483d826a7f0560573a1",
"canvaskit/canvaskit.js.symbols": "bdcd3835edf8586b6d6edfce8749fb77",
"canvaskit/skwasm.wasm": "39dd80367a4e71582d234948adc521c0",
"canvaskit/chromium/canvaskit.js.symbols": "b61b5f4673c9698029fa0a746a9ad581",
"canvaskit/chromium/canvaskit.js": "8191e843020c832c9cf8852a4b909d4c",
"canvaskit/chromium/canvaskit.wasm": "f504de372e31c8031018a9ec0a9ef5f0",
"canvaskit/canvaskit.js": "728b2d477d9b8c14593d4f9b82b484f3",
"canvaskit/canvaskit.wasm": "7a3f4ae7d65fc1de6a6e7ddd3224bc93",
".idea/runConfigurations/main_dart.xml": "2b82ac5d547e7256de51268edfd10dc3",
".idea/libraries/Dart_SDK.xml": "03369fa3b3c74eeee2de8d324a3da218",
".idea/libraries/KotlinJavaRuntime.xml": "4b0df607078b06360237b0a81046129d",
".idea/workspace.xml": "cc5f609be0f96835c87839f62217d14b",
".idea/modules.xml": "9eb6abc0243fed1d9aea62b6ebaa06d8"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
