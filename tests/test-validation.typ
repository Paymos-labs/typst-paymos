#import "@preview/paymos-invoice:0.1.0": *

// 1. Canonical settlement assets: 4 stablecoins + separate gold-backed XAUT
#assert.eq(paymos-stablecoins.len(), 4)
#assert("USDT" in paymos-stablecoins)
#assert("USDC" in paymos-stablecoins)
#assert("USD1" in paymos-stablecoins)
#assert("DAI" in paymos-stablecoins)
#assert("XAUT" not in paymos-stablecoins)
#assert.eq(paymos-gold-assets, ("XAUT",))
#assert.eq(paymos-assets.at("XAUT").category, "gold-backed")
#assert.eq(paymos-assets.at("XAUT").decimals, 6)
#for sc in paymos-stablecoins {
  assert.eq(paymos-assets.at(sc).category, "stablecoin")
  assert.eq(paymos-assets.at(sc).decimals, 2)
}

// 2. Canonical networks: 13 deposit networks, 11 withdrawal networks (NEAR and SUI deposit-only)
#assert.eq(paymos-deposit-networks.len(), 13)
#assert.eq(paymos-withdrawal-networks.len(), 11)
#assert("NEAR" in paymos-deposit-networks)
#assert("SUI" in paymos-deposit-networks)
#assert("NEAR" not in paymos-withdrawal-networks)
#assert("SUI" not in paymos-withdrawal-networks)
#assert(not paymos-networks.at("NEAR").withdrawal)
#assert(not paymos-networks.at("SUI").withdrawal)
#for net in paymos-withdrawal-networks {
  assert(paymos-networks.at(net).deposit)
  assert(paymos-networks.at(net).withdrawal)
}

// Network alias resolution (including Polygon PoS and Arbitrum One)
#assert.eq(resolve-network("Tron"), "TRC20")
#assert.eq(resolve-network("trc20"), "TRC20")
#assert.eq(resolve-network("Ethereum"), "ERC20")
#assert.eq(resolve-network("BNB Smart Chain"), "BEP20")
#assert.eq(resolve-network("bsc"), "BEP20")
#assert.eq(resolve-network("Polygon PoS"), "POLYGON")
#assert.eq(resolve-network("Arbitrum One"), "ARBITRUM")
#assert.eq(resolve-network("Avalanche"), "AVAX")
#assert.eq(resolve-network("Solana"), "SOL")
#assert.eq(try-resolve-network("Bitcoin"), none)
#assert.eq(try-resolve-network("Litecoin"), none)

// Asset-network deposit compatibility
#assert.eq(validate-asset-network("USDT", "Tron"), (asset: "USDT", network: "TRC20"))
#assert.eq(validate-asset-network("USDC", "Base"), (asset: "USDC", network: "BASE"))
#assert.eq(validate-asset-network("USDC", "Sui"), (asset: "USDC", network: "SUI"))
#assert.eq(validate-asset-network("USD1", "Solana"), (asset: "USD1", network: "SOL"))
#assert.eq(validate-asset-network("DAI", "Ethereum"), (asset: "DAI", network: "ERC20"))
#assert.eq(validate-asset-network("XAUT", "ERC20"), (asset: "XAUT", network: "ERC20"))

// 3. Canonical 45 ISO 4217 fiat currencies + minor units
#assert.eq(paymos-fiat-currencies.len(), 45)
#for zero-code in ("JPY", "KRW", "VND", "CLP") {
  assert.eq(currency-decimals(zero-code), 0)
}
#for three-code in ("BHD", "KWD") {
  assert.eq(currency-decimals(three-code), 3)
}
#for two-code in ("USD", "EUR", "GBP", "CHF", "SGD", "AED", "BRL", "TWD") {
  assert.eq(currency-decimals(two-code), 2)
}
#assert.eq(currency-decimals("USDT"), 2)
#assert.eq(currency-decimals("XAUT"), 6)

// 4. All 9 canonical Paymos InvoiceStatus values
#let expected-statuses = (
  "awaiting_client",
  "awaiting_payment",
  "confirming",
  "underpaid_waiting",
  "paid",
  "paid_over",
  "underpaid",
  "expired",
  "cancelled",
)
#assert.eq(paymos-invoice-statuses.len(), 9)
#for s in expected-statuses {
  assert.eq(validate-invoice-status(s), s)
}
#assert.eq(validate-invoice-status("awaiting-client"), "awaiting_client")
#assert.eq(validate-invoice-status("awaiting-payment"), "awaiting_payment")
#assert.eq(validate-invoice-status("underpaid-waiting"), "underpaid_waiting")
#assert.eq(validate-invoice-status("paid-over"), "paid_over")
#assert("pending" not in paymos-invoice-statuses)
#assert("paid_late" not in paymos-invoice-statuses)
#assert("refunded" not in paymos-invoice-statuses)

// 5. Strict Hosted Checkout URL validation — accepted URLs
#let valid-urls = (
  "https://checkout.paymos.io/invoice/inv_01JXYZ84K2M9",
  "https://checkout.paymos.io/invoice/inv_01JXYZ84K2M9?memo=Order%2042#pay",
  "https://pay.paymos.io/i/inv_01JXYZ84K2M9",
  "https://CHECKOUT.PAYMOS.IO/invoice/inv_01JXYZ84K2M9",
  "https://PAY.PAYMOS.IO/i/inv_01JXYZ84K2M9?ref=INV%2D42",
)
#for u in valid-urls {
  assert(is-valid-checkout-url(u), message: "Expected valid URL: " + u)
  assert.eq(validate-checkout-url(u), u)
}

// 6. Strict Hosted Checkout URL validation — rejected URLs
#let invalid-urls = (
  "",
  "http://checkout.paymos.io/invoice/inv_01",
  "HTTPS://checkout.paymos.io/invoice/inv_01",
  "javascript:alert(1)",
  "file:///etc/passwd",
  "data:text/html,hi",
  "https://evil.example/invoice/inv_01",
  "https://paymos.io/docs/overview",
  "https://" + "paymos.io/pay/inv_01",
  "https://" + "paymos.io/i/inv_01",
  "https://api.paymos.io/v1/invoices",
  "https://checkout.paymos.io@evil.com/invoice/inv_01",
  "https://user:pass@checkout.paymos.io/invoice/inv_01",
  "https://checkout.paymos.io.evil.com/invoice/inv_01",
  "https://fake-checkout.paymos.io/invoice/inv_01",
  "https://checkout.paymos.io:8443/invoice/inv_01",
  // Host-specific canonical path enforcement
  "https://checkout.paymos.io",
  "https://checkout.paymos.io/",
  "https://checkout.paymos.io///",
  "https://checkout.paymos.io?foo=bar",
  "https://checkout.paymos.io#frag",
  "https://checkout.paymos.io/i/inv_01",
  "https://pay.paymos.io/invoice/inv_01",
  "https://checkout.paymos.io/invoice/",
  "https://checkout.paymos.io/invoice/inv_01/extra",
  "https://checkout.paymos.io//evil.com",
  "https://checkout.paymos.io/invoice//inv_01",
  "https://checkout.paymos.io/invoice/../admin",
  "https://checkout.paymos.io/invoice/./inv_01",
  // Percent-encoding hardening: malformed escapes, control/DEL bytes, path dots/slashes/backslashes
  "https://checkout.paymos.io/invoice/inv_01%2",
  "https://checkout.paymos.io/invoice/inv_01%ZZ",
  "https://checkout.paymos.io/invoice/inv_01%",
  "https://checkout.paymos.io/invoice/inv_01%00",
  "https://checkout.paymos.io/invoice/inv_01%0a",
  "https://checkout.paymos.io/invoice/inv_01%1F",
  "https://checkout.paymos.io/invoice/inv_01%7f",
  "https://checkout.paymos.io/invoice/%2e%2e",
  "https://checkout.paymos.io/invoice/%2E%2E",
  "https://checkout.paymos.io/invoice/inv%2fadmin",
  "https://checkout.paymos.io/invoice/inv%2Fadmin",
  "https://checkout.paymos.io/invoice/inv%5cadmin",
  "https://checkout.paymos.io/invoice/inv%5Cadmin",
  // Whitespace, control chars, unsafe delimiters
  "https://checkout.paymos.io/invoice/inv 01",
  "https://checkout.paymos.io/invoice/inv_01\nInjected: true",
  "https://checkout.paymos.io/invoice/inv_01\r\n",
  "https://checkout.paymos.io/invoice/inv_01\t",
  "https://checkout.paymos.io/invoice/<script>",
  "https://checkout.paymos.io/invoice/inv_01\\x",
  // Raw and percent-encoded secret/payout/webhook keys
  "https://checkout.paymos.io/invoice/inv_01?k=sk_live_placeholder",
  "https://checkout.paymos.io/invoice/inv_01?k=sk_test_placeholder",
  "https://checkout.paymos.io/invoice/inv_01?k=rk_live_placeholder",
  "https://checkout.paymos.io/invoice/inv_01?k=rk_test_placeholder",
  "https://checkout.paymos.io/invoice/inv_01?k=rs_live_placeholder",
  "https://checkout.paymos.io/invoice/inv_01?k=whsec_placeholder",
  "https://checkout.paymos.io/invoice/inv_01?k=sk%5Flive%5Fplaceholder",
  "https://checkout.paymos.io/invoice/inv_01?k=%73k_live_placeholder",
  "https://checkout.paymos.io/invoice/inv_01?k=%2573k%255Flive%255Fplaceholder",
  "https://checkout.paymos.io/invoice/inv_01?k=whsec%5fplaceholder",
)
#for u in invalid-urls {
  assert(not is-valid-checkout-url(u), message: "Expected invalid URL to be rejected: " + u)
}
#assert(not is-valid-checkout-url(none))
#assert(not is-valid-checkout-url(123))

// 7. Invoice ID validation
#assert.eq(validate-invoice-id("INV-2026-0418"), "INV-2026-0418")
#assert.eq(validate-invoice-id("  inv_01JXYZ  "), "inv_01JXYZ")

= Validation & Catalog Test Suite Passed
All Paymos asset, network, currency, status, and Hosted Checkout URL security assertions passed.
