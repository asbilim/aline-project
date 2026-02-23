## Testing Strategy

1. **MATLAB unit tests** (`tests/matlab_tests.m`): verify preprocessing helpers, feature extraction, and classifier behavior using `matlab.unittest`.
2. **SIL/PIL logs** (`tests/sil_pil_log/`): store artifacts from executing generated code with dataset replays.
3. **Validation notebooks**: use `matlab/scripts/evaluate_model.m` to compare MATLAB predictions vs. generated code output.

Record new test sessions by committing log summaries rather than huge binary files.
