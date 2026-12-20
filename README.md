# ShopSaathi
AI-powered shop management assistant that digitizes handwritten bills, automates inventory management, tracks customer credit and simplifies restocking. Built with Flutter, Serverpod and Qwen Vision by Team Phoenix for YUGMORA '26.

Team Phoenix · YGAI018 · PS4

ShopSaathi helps small shops keep paper billing while tracking stock and customer credit. Upload a handwritten sale or supplier invoice, check the extracted items and confirm the bill. Serverpod saves the photo and edits in PostgreSQL. Each email account has a separate shop.

## Three-minute demo

1. Sign in with a synthetic test account. Choose a customer bill or type `2 Maggi, 1 Oreo`.
2. Verify the editable quantities and prices. Select Ramesh and enter a partial payment.
3. Confirm the sale. Check stock, record a repayment in Khata and inspect the low-stock restock draft.
4. Refresh and reopen the bill. Scanned bills retain a compressed JPEG. Reusing the same scan opens the earlier record.

Use synthetic records only. Review model output before confirming. Payment reminders open an email draft for review. The scanner depends on a running laptop. Manual entry works independently.

## Run on the prepared Windows laptop

Open the shopsaathi folder in VS Code. Run `python run_serverpod.py` and leave it running. Visit http://localhost:8082 in Chrome. Enter a demo email and use the development code printed in the server terminal.

The local launcher loads Qwen and connects it automatically. Wait for Ready in the same terminal before scanning. Home should display Built-in laptop scanner. If an older version is running, stop its scanner and launcher with Ctrl+C in their respective terminals, restart the launcher and refresh Chrome with Ctrl+Shift+R.

Scan one bill. Check the extracted rows and correct them before confirming. Review stock and the customer balance. Refresh to check persistence. Use the same account on other devices connected to the same deployment. The laptop polls the API for jobs. No inbound laptop port is required. The queue is in memory and designed for one server instance. Never share pairing keys or sign-in codes.

## Cloud scanner only

Choose Pair laptop scanner in the deployed app. On the laptop run `python scanner_worker.py`, enter the HTTPS API address displayed in the app and paste the temporary pairing key at the hidden prompt. Wait for Ready. Leave this terminal open. Re-pair after four hours or a Cloud server restart.

## Deployment

From shopsaathi_server run `serverpod cloud auth login`, then `serverpod cloud launch` for first deployment. Select the event account and check credits before confirming. Verify the web link, sign in, pair using the HTTPS API URL and try a synthetic sale. Refresh and check stock on another device. Local PostgreSQL and the old browser preview have separate data stores. There is no automatic import.

## Source checkout

Use the Flutter and Serverpod tools supplied by App Studio. Restore dependencies with `flutter pub get` from the root. Run `python init_local.py` once to create local secrets. From shopsaathi_server run `serverpod generate`, then `serverpod run flutter_build` and `serverpod start`. The Windows fallback launcher expects a prepared local PostgreSQL installation and Flutter under ~/develop/flutter. The ignored database, credentials and build outputs are machine-specific.

The optional scanner uses Python 3 and the Windows LM Studio llama.cpp backend with unsloth/Qwen3.5-4B-GGUF, Qwen3.5-4B-Q4_K_M.gguf and mmproj-F32.gguf. See vision.py for file locations. Model files are external. Manual order entry works without the scanner. Payment reminders open an email draft for human review.
