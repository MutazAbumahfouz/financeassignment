# eWallet

The app is designed to give the user (Account Owner) the ability to top up a maximum of 5
active beneficiaries of their choice. If the account is not verified, they can top up to AED 500 per month
for each beneficiary, and if the account is verified that limit goes up to AED 1,000. In both cases
the total for all beneficiaries can't be more than AED 3,000 per month.

No real backend was used, At first I wanted to connect the project to GCP and use different GCP
tools to create a real backend environment, but since the assignment didn't mention that, I chose to
create a fake backend inside the project, so you can see the full cycle and my process of thinking,
plus run the tests that mimic real scenarios.

# Setup

You need:

- Flutter 3.44 or newer (Dart 3.12)
- iOS simulator or Android emulator

Run:

```bash
flutter pub get
flutter run
```

# Other situations

Situation 1: Verified user

```bash
flutter run --dart-define=VERIFIED=true
```

Situation 2: Offline mode

```bash
flutter run --dart-define=OFFLINE=true
```

Run the app once online before trying it offline, so there is saved data to show.

# Tests

```bash
flutter test
```

What I tested:

- `check_top_up_test`: the balance, the fee and the monthly limits, also when the user reaches the
  limit exactly
- `beneficiary_rules_test`: the nickname length and the UAE phone numbers
- `top_up_bloc_test`: trying again uses the same key, and tapping twice sends only one request
- `beneficiaries_bloc_test`: loading the list, errors, and activate/deactivate
- `api_client_test` and `cached_api_test`: server errors, timeouts and saved data
- `fake_backend_test`: the fee, repeated requests, and starting a new month
- `digits_formatter_test`: how the amounts and phone numbers are shown
- `app_test`: a full top-up and the offline mode, using the real screens

# Architecture

I split the code by feature, and each feature has three layers (domain, data and presentation):

```
lib/
  core/            theme, errors, HTTP client, saved data, formatting
  fake_backend/    works instead of the real server
  features/
    account/         balance and verified status
    beneficiaries/   list, add, activate and deactivate
    top_up/          amounts, limits and sending the top-up
```

- `domain`: the entities and the rules, plain Dart without any Flutter code, so it's easy to test
- `data`: the JSON models and the repositories that call the API
- `presentation`: the Blocs, pages and widgets

I used Bloc for state management. The account, the beneficiaries list, the add form and the top-up
each have their own Bloc, so each one stays small.

The app sends normal HTTP requests, and only `main.dart` knows that the backend is fake. To use a
real server, change `MockClient` to a real `Client` and change the base URL.

# Decisions

- I save the money in fils as `int` and not `double`, because `double` can give wrong results when
  we add numbers.
- Each top-up has its own key (idempotency key). If the connection is lost and the user tries again,
  the app sends the same key, so the backend will not charge them twice.
- The limits are checked in the app and in the backend، The app check is there to give the user a
  fast answer, but the backend has the final decision, because the data in the app can be old.

# Assumptions

- The user is already signed in, since the assignment didn't mention a sign-in process.
- The AED 3 fee is taken from the balance, but it doesn't count in the monthly limits. So to top up
  AED 100, the user needs at least AED 103.
- The user can reach the limit exactly, but can't go over it.
- If the top-up breaks more than one rule, the app shows the monthly limit message first, because
  adding more balance will not solve it.
- Beneficiaries can be deactivated but not deleted. Only the active ones count in the maximum of 5,
  and the inactive ones keep what they used this month.
- The same phone number can't be added twice, so no one can reset the limit by adding it again.
- The new month starts on day 1 at midnight, UAE time.
- UAE mobile numbers start with 050, 052, 054, 055, 056 or 058.
- If there is no connection, the user can see the last saved data but can't top up. I didn't save the
  top-up to send it later, because the user could be charged at a time they don't expect.

# Known limits

- The fake backend saves the data in memory only, so everything resets when the app restarts.
- The offline data is saved using `shared_preferences`, which is not encrypted. In a real app I would
  use secure storage for the balance.
- After activating or deactivating a beneficiary, the offline copy is updated the next time the list
  loads, not directly.
- The top-up key is lost if the user closes the top-up page. If that happens after losing the
  connection, they should check the balance before trying again.
