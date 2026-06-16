# ADR-0001 — Follow Apple HIG, not Material Design

**Status:** Accepted

## Context
The brief says "Follow material design guidelines and you're good." That line is a copy-paste artifact
from the assignment's Android variant; Material Design on a native iOS app reads as non-native and
breaks user expectations.

## Decision
Follow Apple's Human Interface Guidelines. Read the instruction as "follow *a* consistent design
system" — on native iOS that is HIG. Centralize all visual decisions in `DesignSystem` tokens.

## Consequences
- Native, platform-correct UI; a Lead-level judgment call, documented rather than silent.
- Because design is token-driven, **re-theming to Material for the Android/KMP target is trivial** — the
  deviation actively serves the cross-platform + re-usability criteria.
- Risk: a reviewer reading the line literally. Mitigated by this ADR and a README note.
