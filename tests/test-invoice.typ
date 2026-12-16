#import "@preview/paymos-invoice:0.1.0": *

#show: paymos-invoice.with(
  invoice-number: "INV-2026-0999",
  external-order-id: "ORD-TEST-42",
  paymos-invoice-id: "inv_01JTEST999",
  issue-date: "2026-12-16",
  due-date: "2026-12-30",
  status: "confirming",
  currency: "EUR",
  seller: (
    name: "Northwind Cloud Services Ltd.",
    tagline: "Enterprise Infrastructure",
    address: ("24 Bishopsgate", "London EC2N 4BQ, United Kingdom"),
    tax-id: "GB 842 1903 54",
    email: "billing@northwind-cloud.example",
  ),
  buyer: (
    name: "Meridian Data Systems GmbH",
    address: ("Maximilianstrasse 35", "80539 Munich, Germany"),
    tax-id: "DE 319 482 017",
    email: "ap@meridian-data.example",
  ),
  items: (
    (
      description: "Dedicated API Gateway",
      details: "High-availability cluster",
      quantity: 2,
      unit: "nodes",
      unit-price: "499.95",
    ),
    (
      description: "Metered API Requests",
      details: "Sub-minor-unit rate display check (0.0025 EUR/call)",
      quantity: 10000,
      unit: "calls",
      unit-price: "0.0025",
    ),
    (
      description: "Compliance Audit Export",
      quantity: "3.5",
      unit: "hrs",
      unit-price: "180.00",
    ),
  ),
  discount: "50.00",
  tax-percent: "19",
  tax-label: "VAT",
  fee-pass-through: "15.80",
  checkout: (
    payment-url: "https://pay.paymos.io/i/inv_01JTEST999",
    asset: "USDC",
    network: "Base",
    expires-at: "2026-12-30 23:59 UTC",
  ),
  accepted-assets: ("USDT", "USDC", "USD1", "DAI", "XAUT"),
  accepted-networks: paymos-deposit-networks,
  notes: "Render verification covering all canonical invoice statuses, metered unit prices, assets, and networks.",
)

#pagebreak()

== Component Render Matrix

=== All 9 Canonical Invoice Statuses
#stack(
  dir: ltr,
  spacing: 5pt,
  paymos-status-badge("awaiting_client"),
  paymos-status-badge("awaiting_payment"),
  paymos-status-badge("confirming"),
  paymos-status-badge("underpaid_waiting"),
)
#v(6pt)
#stack(
  dir: ltr,
  spacing: 5pt,
  paymos-status-badge("paid"),
  paymos-status-badge("paid_over"),
  paymos-status-badge("underpaid"),
  paymos-status-badge("expired"),
  paymos-status-badge("cancelled"),
)

=== All 4 Stablecoins and Gold-Backed XAUT
Stablecoins:
#paymos-asset-badge("USDT", network: "TRC20")
#h(4pt)
#paymos-asset-badge("USDC", network: "Arbitrum One")
#h(4pt)
#paymos-asset-badge("USD1", network: "Solana")
#h(4pt)
#paymos-asset-badge("DAI", network: "ERC20")

Gold-backed asset:
#paymos-asset-badge("XAUT", network: "Ethereum")

=== All 13 Mainnet Deposit Networks
#paymos-network-badges(paymos-deposit-networks, show-code: true)

=== Multi-Precision Monetary Formatting
- Zero-decimal fiat: #paymos-amount("45000", "JPY")
- Two-decimal fiat: #paymos-amount("1250.50", "USD")
- Three-decimal fiat: #paymos-amount("84.250", "KWD")
- Two-decimal stablecoin: #paymos-amount("990.00", "USDT")
- Six-decimal gold-backed asset: #paymos-amount("0.375000", "XAUT")

=== Standalone Checkout Callout
#paymos-checkout-callout(
  "https://checkout.paymos.io/invoice/inv_01JTEST_GOLD",
  "inv_01JTEST_GOLD",
  "0.250000",
  "XAUT",
  asset: "XAUT",
  network: "ERC20",
  expires-at: "2026-12-25 12:00 UTC",
)
