# Dart Rules

- Use sound null safety and explicit types at public boundaries.
- Prefer immutable value objects where practical, without Freezed.
- Write handwritten fromJson/toJson methods and validate untrusted payloads.
- Use sealed classes only when supported by the pinned Dart SDK; otherwise use explicit result/error types.
- Avoid dynamic except at serialization boundaries, then validate immediately.
- Keep functions focused and side effects explicit.
- Use meaningful names and document non-obvious invariants.
- Run dart format and flutter analyze; do not suppress lints without a reason.
- No code generation, build_runner, or generated serializers.
