# API contract

What `RemoteAuthService` expects from your backend. It is plain REST with JSON and JWT bearer tokens. If your
API differs, change the paths in `lib/core/constants/api_constants.dart` and the parsing in
`lib/features/auth/models/auth_session.dart` (login response) and `token_refresher.dart` (refresh response).

The base URL comes from the environment: `API_BASE_URL` in `env/<flavor>.json`. Turn the real backend on with
`"USE_MOCK_AUTH": false` (staging and prod already do).

All requests send `Accept: application/json`, and authenticated requests send `Authorization: Bearer <access_token>`.

## Endpoints

| Purpose | Request | Success response |
|---|---|---|
| Sign in | `POST /auth/login` `{ "email", "password" }` | `200` login body (below) |
| Create account | `POST /auth/register` `{ "name", "email", "password" }` | `200`/`201`, body ignored |
| Refresh token | `POST /auth/refresh` `{ "refresh_token" }` | `200` `{ "access_token", "refresh_token"? }` |
| Forgot password | `POST /auth/forgot-password` `{ "email" }` | `200`, body ignored |
| Change password | `POST /auth/change-password` `{ "current_password", "new_password" }` | `200`, body ignored |
| Sign out | `POST /auth/logout` | any 2xx, body ignored |
| Delete account | `DELETE /auth/account` | any 2xx, body ignored |

### Login body
```json
{
  "access_token": "eyJ...",
  "refresh_token": "eyJ...",
  "user": { "id": 7, "name": "Jane", "email": "jane@example.com" }
}
```
`refresh_token` is optional. Without it the user is signed out when the access token expires. `user.id` may be a
string or a number.

### Refresh body
```json
{ "access_token": "eyJ...", "refresh_token": "eyJ..." }
```
Include a new `refresh_token` only if your server rotates them; otherwise the stored one is kept.

## Errors
Any non-2xx response is shown to the user using the message in the JSON body. These shapes are understood:

```json
{ "message": "Email already registered." }
{ "error": "Email already registered." }
{ "detail": "Email already registered." }
{ "error": { "message": "Email already registered." } }
```
Without a message the app falls back to the HTTP status text.

## Behavior to know
- **`401` on a normal request:** the app calls `/auth/refresh` once (shared by all requests that fail at the same time),
  retries the original request with the new token, and if the refresh fails signs the user out with
  "Your session expired. Please sign in again."
- **No refresh on** login, register, refresh, logout and forgot-password (`ApiConstants.noRefreshPaths`), so a wrong
  password shows its message instead of triggering a refresh.
- **Sign out** always clears the session on the device, even if `/auth/logout` fails (offline, expired token).
- **Delete account** clears the session only after the server accepts the deletion.
- **Register does not sign in.** The user returns to the login screen. If your API returns tokens on register, call
  login afterwards or extend `RemoteAuthService.signUp`.
- **Cached user:** the app restores the session at startup from the saved token and user without calling the server.
  Add a `GET /auth/me` call in `RemoteAuthService.currentUser()` if you need to re-validate at launch.

## Adding your own endpoints
Build a repository on `apiClientProvider` (it already has the token, refresh, retry and logging interceptors):

```dart
final leadsRepositoryProvider = Provider((ref) => LeadsRepository(ref.watch(apiClientProvider)));

class LeadsRepository {
  LeadsRepository(this._api);
  final ApiClient _api;

  Future<Result<List<Lead>>> list() => _api.get<List<Lead>>(
        '/leads',
        fromJson: (json) => (json as List).map((e) => Lead.fromJson(e)).toList(),
      );
}
```
Failures arrive as a `Result.failure(Failure)` with the server's message already extracted.
