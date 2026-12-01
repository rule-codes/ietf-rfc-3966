# ietf-rfc-3966

Use this package to read and write `tel` URIs (RFC 3966), for example to turn a phone number into a dialling link. Read a URI with `IETF.RFC.`3966`.URI("tel:+1-201-555-0123")` and write it with `description`. Make the URI of a number you already have with `IETF.RFC.`3966`.URI(_:)` from an `ITU.T.E.`164`.Number` of swift-itu-t-e-164, which reads written numbers such as `+31 (0)20 123 4567`. A URI holds a `IETF.RFC.`3966`.Number`, which is `.global` (an E.164 number) or `.local` (digits and their `phone-context`), the `extension` (`ext`) or the `subaddress` (`isub`), and the other `parameters`. Malformed input throws `IETF.RFC.`3966`.Error`. The package does not place calls and does not percent-decode values for you.

## Laws

- The scheme `tel:` and the names `ext`, `isub` and `phone-context` are read without regard to case and are written in lower case.
- A global number is `+`, then digits and the visual separators `-`, `.`, `(` and `)`. Its digits must be an E.164 number: an assigned country code and at most 15 digits in all (section 5.1.4). A `(0)` is a digit `0`, as RFC 3966 says, not a trunk prefix that is left out. Spaces are refused (section 5.1.1).
- A local number is hexadecimal digits, `*` and `#`, with visual separators, and must have a `phone-context` (section 5.1.5). A global number with a `phone-context` is refused.
- A `phone-context` is a domain name or global number digits, such as `+1-914-555`. The digits are a prefix, so they are not checked against E.164.
- `ext` holds digits and visual separators, at least one digit. `isub` holds URI characters and `%` triples; it cannot hold `;`, which separates parameters. A URI may not have both `ext` and `isub` (section 5.3).
- Other parameters are `name` or `name=value` with the grammar of section 3. They are kept as written, `%` triples included, in the order given. A name that starts with `m-` is mandatory; `isMandatory` tells you so, and the caller must not use a URI with a mandatory parameter it does not know (section 5.4).
- A parameter name may appear once, compared without regard to case; a repeat is refused as `repeatedParameter`.
- Reading accepts parameters in any order. Writing gives the number as written, then `ext` or `isub`, then `phone-context`, then the other parameters sorted by name, as section 3 requires. So a URI written in that order reads back to the same text.
- Equality follows section 4. Two URIs are equal when both numbers are global or both local, the digits are equal without visual separators, the contexts are equal (a domain name as a host name, with or without a final `.`; global number digits without separators), `ext` is equal without separators, and the other parameters are equal by name, in any order. All comparisons ignore case, and a `%` triple of an unreserved character equals that character. Hashing agrees with equality.
- Writing a value and reading it back gives an equal value.
