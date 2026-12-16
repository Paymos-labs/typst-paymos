# Security Policy

## Reporting a Vulnerability

If you discover a security issue in `paymos-invoice` (`Paymos-labs/typst-paymos`), please report it privately to **security@paymos.io** rather than opening a public GitHub issue.

Please include:

- A concise description of the issue and affected file(s)
- A minimal `.typ` reproduction snippet
- Your `typst --version` output

## Compile-Time Security Guarantees

1. **Pure Typst Execution (Zero Network or Native Plugins):** `paymos-invoice` uses only the Typst standard library (`>= 0.12.0`). It ships no WASM plugins, makes no network calls, and performs no filesystem access outside its own package modules.
2. **Strict Hosted Checkout URL Allowlist:** `validate-checkout-url` and `paymos-checkout-callout` accept only lowercase `https://` URLs targeting `https://checkout.paymos.io/invoice/<id>` or `https://pay.paymos.io/i/<id>`. Non-HTTPS schemes, foreign hosts, lookalike subdomains, userinfo credentials (`@`), non-standard ports, empty or extra path segments, dot-segments, malformed percent-encoding, percent-encoded control/DEL bytes (`%00`–`%1F`, `%7F`), percent-encoded path dots/slashes/backslashes (`%2e`, `%2f`, `%5c`), whitespace, and unsafe delimiters panic at compile time.
3. **Credential Leak Prevention (Raw & Percent-Encoded):** URLs and invoice identifiers containing Paymos secret, payout, or webhook signing key prefixes (`sk_live_`, `sk_test_`, `rk_live_`, `rk_test_`, `rs_live_`, `rs_test_`, `whsec_`) — including percent-encoded variants such as `sk%5Flive%5F` or `%73k_live_` — are rejected at compile time so private credentials cannot be embedded in distributed PDFs.
4. **Exact Fixed-Decimal Monetary Arithmetic:** All invoice calculations run on Typst's native `decimal` type (enforcing a strict 28-digit ceiling), normalize negative zero, and explicitly reject `float` monetary values, sub-minor-unit monetary totals, negative quantities, negative unit prices, discounts exceeding subtotals, and malformed numeric strings.
5. **Server-Side Settlement Verification:** Generated invoice PDFs direct payers to Paymos Hosted Checkout (`https://checkout.paymos.io/invoice/<id>` or `https://pay.paymos.io/i/<id>`). Always fulfill orders only after verifying signed `invoice.paid` webhooks on your server via `https://api.paymos.io` — see [Paymos Documentation](https://paymos.io/docs/overview).
