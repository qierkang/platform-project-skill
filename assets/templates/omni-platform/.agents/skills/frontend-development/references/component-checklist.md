# Component Checklist

Load this checklist only for component, page, or interaction work.

- Ownership: the component owns only the state and effects it needs.
- Props: public props are typed, minimal, and describe domain intent.
- Effects: use effects only to synchronize with an external system.
- Accessibility: semantic controls, labels, keyboard operation, and visible focus are preserved.
- States: loading, empty, error, success, disabled, and destructive actions are represented when applicable.
- Layout: content does not overlap, jump, or become unreachable at supported widths.
- Data: server data, local UI state, and URL state are not mixed without a clear owner.
- Performance: optimize only measured or structurally obvious hot paths; avoid speculative memoization.
- Tests: prefer user-observable behavior over implementation details when a test harness exists.
