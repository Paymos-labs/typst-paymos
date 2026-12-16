#import "@preview/paymos-invoice:0.1.0": calculate-invoice-totals
#let _ = calculate-invoice-totals(
  ((description: "Item", quantity: 1, unit-price: "100.00"),),
  currency: "USD",
  tax-percent: "100.01",
)
