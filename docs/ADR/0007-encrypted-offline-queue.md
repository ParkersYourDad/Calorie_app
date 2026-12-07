# ADR 0007: Encrypted offline operation queue

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

Mobile capture and future health-log writes must survive transient network loss. Pending operations may contain sensitive nutrition, activity, or wellbeing data and must not be written to disk in plaintext.

## Decision

- Use a small encrypted file-backed queue for pending sync operations in the application-support directory.
- Encrypt the complete queue envelope with AES-256-GCM using the `cryptography` package.
- Generate a random 256-bit data key and store it through `flutter_secure_storage`.
- Keep identifiers, payloads, timestamps, retry state, and operation types inside the encrypted envelope.
- Store account ownership inside the encrypted payload and filter every read/count by owner.
- Support idempotency keys, retry scheduling, and ordered pending reads.
- If the key is missing while an encrypted queue file exists, fail closed and do not replace the data.
- Serialize concurrent queue mutations within the process.

## Consequences

- The queue is suitable for pending sync operations, not as a queryable nutrition/activity database.
- A domain data store and migration strategy must be selected before product logs are persisted locally.
- Key rotation, multi-isolate coordination, and recovery from device-level secure-storage loss require explicit future design.
