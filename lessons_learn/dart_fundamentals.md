# Dart Fundamentals

## 1. Integer Division (`~/`) vs Normal Division (`/`) & Using `int` for Coins

### Why `int` with `~/` can never produce a floating-point number
In Dart, there are two division operators:

| Operator | Name | Return Type | Example (`540` and `120`) |
|---|---|---|---|
| **`/`** | Normal division | `double` | `540 / 120` $\rightarrow$ `4.5` |
| **`~/`** | Truncating integer division | `int` | `540 ~/ 120` $\rightarrow$ `4` (remainder dropped) |

* Because `~/` always returns an `int` (dropping the fractional part), expressions like `actualSeconds ~/ 60` or `actualSeconds ~/ 120` can **never** produce a floating-point number.
* Dart is statically typed, so even if you accidentally wrote `/` instead of `~/`, the compiler would immediately warn you that a `double` cannot be assigned to an `int`.

### Why `int` is best practice for coins / currency
1. **Whole-number domain:** Star Coins are always whole coins (e.g., `2`, `4`, `25` — never `4.5`), matching the "round down odd minutes" rule.
2. **No floating-point precision bugs:** `double` arithmetic in computers can produce tiny rounding errors (e.g., `0.1 + 0.2 == 0.30000000000000004`), whereas `int` math is always 100% exact.
