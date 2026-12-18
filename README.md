# Designing Helpful Empty, Skeleton Loading, and Recoverable Error States (Thiết kế trạng thái Empty, Skeleton Loading và lỗi có thể khôi phục)

> **Category / Danh mục:** UI/UX & Design Systems | **Repository:** `vbc-official/uxd-empty-loading-error-states` | **License:** MIT

- **EN:** Specifies resilient UI state machines covering first-use empty states, zero-search states, skeleton/progressive loading, and actionable recoverable error states to eliminate dead ends.
- **VI:** **Thiết kế trạng thái Empty, Skeleton Loading và lỗi có thể khôi phục** - Đặc tả đầy đủ máy trạng thái UI cho màn hình trống lần đầu, kết quả tìm kiếm bằng không, tải khung xương từng phần và thông báo lỗi có hướng dẫn khắc phục để loại bỏ ngõ cụt trải nghiệm.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Designing Helpful Empty, Skeleton Loading, and Recoverable Error States** (**Thiết kế trạng thái Empty, Skeleton Loading và lỗi có thể khôi phục**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Designing new views, tables, dashboards, or feeds before handing them off to engineering.
- Replacing generic spinners and vague 'Something went wrong' banners with contextual guidance.
- Reducing user drop-off during slow network requests, permission blocks, or empty onboarding workspaces.

**Sample Prompts (EN / VI):**
- *"Use `uxd-empty-loading-error-states` to execute Designing Helpful Empty, Skeleton Loading, and Recoverable Error States for my current project."*
- *"Áp dụng skill `uxd-empty-loading-error-states` (Thiết kế trạng thái Empty, Skeleton Loading và lỗi có thể khôi phục) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Designing Helpful Empty, Skeleton Loading, and Recoverable Error States."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Every data-driven component must specify five states: Ideal, Empty (first-use vs. filtered), Loading, Partial/Offline, and Error.
- Skeleton loaders must mirror the exact layout geometry of incoming content to prevent Cumulative Layout Shift (CLS).
- Error states must never blame the user; state what happened, why (when helpful), and provide an immediate recovery action.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Screen / Component Scope** | Target view, widget, or async workflow being specified. |
| **Failure & Latency Modes** | Expected network timeouts, 403 permission errors, 404 missing resources, validation errors, and rate limits. |
| **Empty Scenarios** | Distinction between first-time user onboarding, user-cleared lists, and zero-match search/filters. |
| **Recovery Capabilities** | Available actions such as retry, undo, clear filters, request access, or offline queue. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Screen / Component Scope": "<Target view, widget, or async workflow being spe>",
  "Failure & Latency Modes": "<Expected network timeouts, 403 permission errors>",
  "Empty Scenarios": "<Distinction between first-time user onboarding, >",
  "Recovery Capabilities": "<Available actions such as retry, undo, clear fil>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Map the Complete State Matrix
  - Enumerate all non-ideal states for the screen: initial empty, zero-results, loading (<300ms vs. >300ms vs. >10s), partial failure, and full failure.
  - Define state transition triggers (e.g., retry button, filter reset, background polling).

### Step 2: Design Actionable Empty States
  - For first-use empty states, explain the value of the feature in one sentence and provide a single primary CTA (plus optional sample data/template).
  - For zero-search or zero-filter states, display active criteria and provide a one-click 'Clear all filters' button.

### Step 3: Specify Loading Thresholds & Skeleton Geometry
  - Suppress loaders for requests under 200-300ms to avoid jarring flash-of-spinner.
  - Build skeleton placeholders matching final card/row dimensions, reserving fixed heights to keep CLS near 0, and add progress text for tasks > 5s.

### Step 4: Design Recoverable Error & Partial-Data States
  - Use inline error containers for widget-level failures so the rest of the dashboard remains usable.
  - Preserve user-entered form data on submission failure and pair each error with a concrete next step (Retry, Edit, Contact Admin).

### Step 5: Verify Accessibility & Screen Reader Announcements
  - Add aria-busy='true' during loading and polite/assertive aria-live regions for async status changes.
  - Ensure error recovery buttons and links are keyboard-focusable in logical DOM order.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Timing Thresholds: < 200ms = no indicator; 200ms-1000ms = subtle skeleton/inline spinner; > 5s = determinate progress or status message; > 15s = cancel/background option.
- Empty State Formula: Clear Headline (what belongs here) + Concise Benefit/Reason + Single Primary CTA.
- Error State Formula: Plain-Language Problem + Preserved User Input + Direct Recovery Action.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Showing an empty state illustration before data finishes fetching, causing a jarring flash before content pops in.
- [!] Using a full-page error screen when only one secondary widget failed to load.
- [!] Hiding the 'Retry' button or clearing form inputs when a 500 or network timeout occurs.

### Verification Checklist
- [ ] 5-state UI matrix (Ideal, Empty-First, Empty-Filtered, Loading, Error) for every target view.
- [ ] Skeleton layout specs with exact dimensions matching loaded components.
- [ ] Microcopy and CTA mapping for 403, 404, 500, offline, and timeout scenarios.
- [ ] Accessibility checklist covering aria-live, aria-busy, and focus preservation on retry.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/uxd-empty-loading-error-states.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\uxd-empty-loading-error-states` (Windows) or `~/.gemini/config/plugins/uxd-empty-loading-error-states` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/uxd-empty-loading-error-states/` into `.agents/skills/uxd-empty-loading-error-states` or `.claude/skills/uxd-empty-loading-error-states`.

### Repository Layout / Cấu trúc tệp
```text
uxd-empty-loading-error-states/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/uxd-empty-loading-error-states/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
