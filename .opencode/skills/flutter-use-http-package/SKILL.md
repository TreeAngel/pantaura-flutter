---
name: flutter-use-http-package
description: Request REST API dengan package http. Use when making HTTP GET/POST/PUT/DELETE requests, handling status codes, headers, and timeouts.
---

# HTTP Request Flutter

## Use when
- Berkomunikasi dengan REST API, mengirim header/token, atau meng-upload data.

## Workflow
1. Tambahkan `http: ^1.x` ke `dependencies` (bila memakai Dio, lihat catatan proyek).
2. `final response = await http.get(Uri.parse(url), headers: {...}).timeout(const Duration(seconds: 15));`
3. Cek `response.statusCode`; parse `jsonDecode(response.body)` hanya untuk 2xx.
4. POST/PUT: `http.post(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode(data))`.
5. Tangani `SocketException`, `TimeoutException`, `FormatException` dengan pesan user-friendly.
6. Taruh logic di service/repository, bukan di widget; inject client agar mudah di-test.

## Catatan proyek
- AGENT.md mewajibkan **Dio** (`dio: ^5.11.1`) untuk project ini, dengan interceptor auth, header JSON, dan mapping `ApiException`. Gunakan pola di `lib/core/network/` dan `lib/core/services/`, bukan `package:http`, kecuali user meminta lain.
- Base URL: `https://pantaura.mizaru.my.id/api/v1` (lihat API.md).
