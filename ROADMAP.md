# SessionLens Roadmap

## v0.1.0 - Foundations ✅
- [x] Provider Pattern architecture
- [x] Initial models (`Execution`, `Loop`, `Message`, `Collection`)
- [x] OpenCode Provider support
- [x] ERB-based HTML report generation
- [x] Added MIT LICENSE file

---

## v0.2.0 - Stability & Quality ✅ (Partial)

### High Priority
- [ ] Add test suite with RSpec
  - Unit tests for models (`Execution`, `Loop`, `Message`, `Collection`)
  - Unit tests for `OpenCodeProvider`
  - Integration tests for full conversion pipeline
- [x] Add `.ruby-version` file (recommend Ruby 3.0+)
- [x] Remove unnecessary Gemfile dependencies (`erb`, `json` are stdlib)
- [x] Fix potential division by zero in TPS calculation
- [ ] Add error handling for ERB template rendering

### Code Quality
- [x] Convert `ToolCall` from Struct to proper class (consistency with other models)
- [ ] Add RuboCop for style enforcement
- [x] Add version constant in `lib/session_lens/version.rb`
- [ ] Extract CLI logic from `convert.rb` into `SessionLens::CLI` class

### Documentation
- [ ] Add inline YARD documentation for all public methods
- [ ] Document JSON schema for each provider
- [ ] Add contributing guidelines (CONTRIBUTING.md)

---

## v0.3.0 - Enhanced Features

### Reporting Improvements
- [ ] Add interactive timeline view (collapsible sections)
- [ ] Support for multiple sessions in single report
- [ ] Export to JSON summary format
- [ ] Add dark mode toggle
- [ ] **Search & Filter**: Search message content and filter by role or tool
- [ ] **Step-by-Step Replay**: Interactive UI to "play" through the session turn-by-turn
- [ ] **Mermaid.js Integration**: Generate sequence diagrams for tool-heavy sessions

### Templates
- [ ] Extract HTML partials from template
  - `_message.html.erb`
  - `_tool_call.html.erb`
  - `_stats.html.erb`
- [ ] Support custom template themes (e.g., `--theme light|dark|github`)

### Performance
- [ ] Add streaming support for large JSON files
- [ ] Implement lazy parsing for huge sessions (>10K messages)

---

## v0.4.0 - Multi-Provider Support

### Planned Providers
- [x] **Gemini Provider** - Google Gemini / Vertex AI logs
- [ ] **Claude Provider** - Anthropic Claude exports
- [ ] **OpenAI Provider** - ChatGPT conversation exports
- [ ] **Groq Provider** - High-speed inference logs

### Provider Infrastructure
- [ ] Create `BaseProvider` abstract class
- [x] Add provider detection (auto-detect format from JSON)
- [ ] Provider registry system for extensibility

---

## v0.5.0 - Developer Experience

### CLI Enhancements
- [ ] Add `--verbose` flag for detailed output
- [ ] Add `--format` option (html, json, markdown, pdf)
- [ ] Add `--filter` option (by role, date range, tool name)
- [ ] Add `--watch` mode to auto-rebuild on file changes
- [ ] Support reading from stdin
- [ ] **Redact Mode**: CLI flag to mask PII (Passwords, API Keys, Emails)
- [ ] **GitHub Action**: Official integration for generating reports in CI/CD

### Distribution
- [ ] Package as Ruby gem
- [ ] Add Homebrew formula
- [ ] Docker image for non-Ruby users

---

## v0.6.0 - Advanced Analytics

### Metrics Dashboard
- [ ] Cost analysis over time
- [ ] Token usage trends
- [ ] Tool call success rates
- [ ] Latency distributions
- [ ] **Token Usage Breakdown**: Visual charts (treemap/sunburst) for consumption
- [ ] **Latency Heatmap**: Visual indicator of bottlenecks (Model vs. External Tool)

### Insights
- [ ] Pattern detection in prompts
- [ ] Error analysis and suggestions
- [ ] Performance recommendations
- [ ] **PDI Masking**: Automatically identify and mask sensitive data in reports
- [ ] **Hallucination Risk Highlighting**: Identify potential inconsistencies in tool usage

---

## Future Considerations

- **Session Comparison (Diff)**: Side-by-side view to compare prompt/model changes
- **Multi-Agent (Swarm) Support**: Visualize hand-offs between different agents
- **Feedback Annotation**: UI for "voting" or commenting on turns for dataset fine-tuning
- **Snapshot & Share**: Export to a single portable HTML file with all assets embedded
- Web interface for real-time visualization
- Integration with OpenCode directly (plugin architecture)
- API endpoints for programmatic access
- Offline portability (embed all JS/CSS assets in single HTML)

---

## Provider Implementation Guide
... (rest of the file)


To add a new provider:

1. Create `lib/session_lens/providers/{name}_provider.rb`
2. Implement `self.parse(json) -> Execution` class method
3. Map provider-specific JSON to domain models:
   - `Execution`
   - `Loop`
   - `Message`
   - `ToolCall`
4. Register in `PROVIDERS` hash in `convert.rb`
5. Add tests in `spec/providers/{name}_provider_spec.rb`

---

## Version History

| Version | Status | Target Date |
|---------|--------|-------------|
| v0.1.0 | ✅ Current | - |
| v0.2.0 | 📋 Planned | TBD |
| v0.3.0 | 📋 Planned | TBD |
| v0.4.0 | 🗓 Future | TBD |