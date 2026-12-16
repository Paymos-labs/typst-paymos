#import "@preview/paymos-invoice:0.1.0": *

// 1. Exact decimal arithmetic (zero IEEE-754 drift)
#assert.eq(add-decimals(("0.1", "0.2")), decimal("0.3"))
#assert.eq(
  add-decimals(("0.1", "0.1", "0.1", "0.1", "0.1", "0.1", "0.1", "0.1", "0.1", "0.1")),
  decimal("1.0"),
)
#assert.eq(add-decimals(()), decimal(0))

// 2. High-precision 6-decimal crypto arithmetic (USDT micro-units / XAUT)
#assert.eq(mul-decimal("125.123456", "3"), decimal("375.370368"))
#assert.eq(mul-decimal("0.000001", "1000000"), decimal("1"))
#assert.eq(format-decimal("0.123456", scale: 6), "0.123456")
#assert.eq(format-decimal("0.125", scale: 6), "0.125000")
#assert.eq(format-decimal("1234567.89", scale: 2), "1,234,567.89")
#assert.eq(format-decimal("15000", scale: 0), "15,000")
#assert.eq(format-decimal("42.125", scale: 3), "42.125")
#assert.eq(format-decimal("999.99", scale: 2, thousands-sep: ""), "999.99")

// 3. Deterministic rounding modes (half-up, half-even, floor) & negative-zero normalization
#assert.eq(round-decimal("1.005", scale: 2, mode: "half-up"), decimal("1.01"))
#assert.eq(round-decimal("2.345", scale: 2, mode: "half-even"), decimal("2.34"))
#assert.eq(round-decimal("2.355", scale: 2, mode: "half-even"), decimal("2.36"))
#assert.eq(round-decimal("2.3451", scale: 2, mode: "half-even"), decimal("2.35"))
#assert.eq(round-decimal("1.999", scale: 2, mode: "floor"), decimal("1.99"))
#assert.eq(round-decimal("9.999", scale: 2, mode: "half-up"), decimal("10.00"))
#assert.eq(format-decimal("-0.001", scale: 2), "0.00")
#assert.eq(format-decimal(decimal("-0.00"), scale: 2), "0.00")
#assert.eq(format-decimal("-1234.5", scale: 2), "-1,234.50")

#let neg-zero-parsed = try-parse-decimal("-0.00", allow-negative: true)
#assert(neg-zero-parsed.ok)
#assert.eq(neg-zero-parsed.value, decimal(0))
#assert.eq(str(neg-zero-parsed.value), "0")

// 4. 28-digit fixed-decimal ceiling enforcement (fails gracefully without compiler crash)
#let max-28 = try-parse-decimal("123456789012345678.1234567890")
#assert(max-28.ok)
#let over-28-frac = try-parse-decimal("123456789012345678.12345678901")
#assert(not over-28-frac.ok)
#let over-28-int = try-parse-decimal("99999999999999999999999999999")
#assert(not over-28-int.ok)

// 5. Percentage computation
#assert.eq(compute-percentage("1000.00", "1.0", scale: 2, mode: "floor"), decimal("10.00"))
#assert.eq(compute-percentage("99.99", "1.0", scale: 2, mode: "floor"), decimal("0.99"))
#assert.eq(compute-percentage("333.33", "7.5", scale: 2, mode: "half-up"), decimal("25.00"))
#assert.eq(compute-percentage("500.00", "0", scale: 2), decimal("0.00"))

// 6. Strict non-panicking parser validation
#assert(try-parse-decimal("0").ok)
#assert(try-parse-decimal("0.00").ok)
#assert(try-parse-decimal(42).ok)
#assert(try-parse-decimal(decimal("12.3456")).ok)
#assert(try-parse-decimal("-12.50", allow-negative: true).ok)
#assert(try-parse-decimal("1.23", max-decimals: 2).ok)
#assert(try-parse-decimal(decimal("1.2300"), max-decimals: 2).ok)

// Reject floats, negatives, malformed strings, and precision overflow
#assert(not try-parse-decimal(0.1).ok)
#assert(not try-parse-decimal(19.99).ok)
#assert(not try-parse-decimal(-1).ok)
#assert(not try-parse-decimal("-0.01").ok)
#assert(not try-parse-decimal(decimal("-0.0001")).ok)
#assert(not try-parse-decimal("").ok)
#assert(not try-parse-decimal(" ").ok)
#assert(not try-parse-decimal("NaN").ok)
#assert(not try-parse-decimal("Infinity").ok)
#assert(not try-parse-decimal("-Infinity").ok)
#assert(not try-parse-decimal("1e5").ok)
#assert(not try-parse-decimal(".5").ok)
#assert(not try-parse-decimal("10.").ok)
#assert(not try-parse-decimal("00.50").ok)
#assert(not try-parse-decimal("+10.00").ok)
#assert(not try-parse-decimal("1,000.00").ok)
#assert(not try-parse-decimal("10.00 ").ok)
#assert(not try-parse-decimal(" 10.00").ok)
#assert(not try-parse-decimal("abc").ok)
#assert(not try-parse-decimal(none).ok)
#assert(not try-parse-decimal(true).ok)
#assert(not try-parse-decimal("1.234", max-decimals: 2).ok)
#assert(not try-parse-decimal(decimal("1.234"), max-decimals: 2).ok)

// 7. Invoice totals calculation across fiat (0/2/3 decimals), metered rates, and crypto (2/6 decimals)
#let usd-totals = calculate-invoice-totals(
  (
    (description: "Cluster A", quantity: 2, unit-price: "1450.00"),
    (description: "Replica B", quantity: 1, unit-price: "680.50"),
    (description: "Egress C", quantity: "14.5", unit-price: "28.40"),
    (description: "Metered API Calls", quantity: 10000, unit-price: "0.0025"),
  ),
  currency: "USD",
  discount: "150.00",
  tax-percent: "10",
  fee-pass-through: "12.50",
)
#assert.eq(usd-totals.subtotal, decimal("4017.30"))
#assert.eq(usd-totals.discount, decimal("150.00"))
#assert.eq(usd-totals.taxable-subtotal, decimal("3867.30"))
#assert.eq(usd-totals.tax, decimal("386.73"))
#assert.eq(usd-totals.fee, decimal("12.50"))
#assert.eq(usd-totals.total, decimal("4266.53"))

#let jpy-totals = calculate-invoice-totals(
  ((description: "Tokyo edge node", quantity: 3, unit-price: "12500"),),
  currency: "JPY",
)
#assert.eq(jpy-totals.scale, 0)
#assert.eq(jpy-totals.total, decimal("37500"))

#let kwd-totals = calculate-invoice-totals(
  ((description: "Regional retainer", quantity: 2, unit-price: "125.375"),),
  currency: "KWD",
)
#assert.eq(kwd-totals.scale, 3)
#assert.eq(kwd-totals.total, decimal("250.750"))

#let xaut-totals = calculate-invoice-totals(
  ((description: "Gold-denominated settlement", quantity: 2, unit-price: "0.125500"),),
  currency: "XAUT",
)
#assert.eq(xaut-totals.scale, 6)
#assert.eq(xaut-totals.total, decimal("0.251000"))

= Decimal Arithmetic Test Suite Passed
All exact decimal arithmetic, 28-digit ceiling, rounding, formatting, and total calculation assertions passed.
