# Flowpay

Flowpay is a small Flutter wallet UI demo based on the provided sample. It uses in-memory balances, example recipients, fixed exchange rates, and the demo PIN `1234`. It does not move real money, connect to a financial institution, or provide production security.

## Run the app

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install).
2. Clone this repository and enter its directory.
3. Generate the platform-specific Flutter project files:

   ```sh
   flutter create . --project-name flowpay
   ```

4. Fetch dependencies and launch on an available device or emulator:

   ```sh
   flutter pub get
   flutter run
   ```

## Demo accounts

- `ali@flowpay.com` — Ali Khan (Pakistan)
- `john@flowpay.com` — John Doe (USA)
- `sara@flowpay.com` — Sara Ahmed (UAE)

Tap a recipient to fill in their Flowpay ID and suggested receiving currency. Transfers require the demo PIN `1234`. Balances and transaction history reset when the app restarts.

Exchange rates are hard-coded examples and are not live financial data.
