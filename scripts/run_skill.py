#!/usr/bin/env python3
"""Python runner and input validator for uxd-empty-loading-error-states."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "280",
  "slug": "uxd-empty-loading-error-states",
  "title": "Designing Helpful Empty, Skeleton Loading, and Recoverable Error States",
  "description": "Specifies resilient UI state machines covering first-use empty states, zero-search states, skeleton/progressive loading, and actionable recoverable error states to eliminate dead ends.",
  "category": "UI/UX & Design Systems",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Screen / Component Scope",
      "detail": "Target view, widget, or async workflow being specified."
    },
    {
      "field": "Failure & Latency Modes",
      "detail": "Expected network timeouts, 403 permission errors, 404 missing resources, validation errors, and rate limits."
    },
    {
      "field": "Empty Scenarios",
      "detail": "Distinction between first-time user onboarding, user-cleared lists, and zero-match search/filters."
    },
    {
      "field": "Recovery Capabilities",
      "detail": "Available actions such as retry, undo, clear filters, request access, or offline queue."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Map the Complete State Matrix",
      "actions": [
        "Enumerate all non-ideal states for the screen: initial empty, zero-results, loading (<300ms vs. >300ms vs. >10s), partial failure, and full failure.",
        "Define state transition triggers (e.g., retry button, filter reset, background polling)."
      ]
    },
    {
      "stepTitle": "Design Actionable Empty States",
      "actions": [
        "For first-use empty states, explain the value of the feature in one sentence and provide a single primary CTA (plus optional sample data/template).",
        "For zero-search or zero-filter states, display active criteria and provide a one-click 'Clear all filters' button."
      ]
    },
    {
      "stepTitle": "Specify Loading Thresholds & Skeleton Geometry",
      "actions": [
        "Suppress loaders for requests under 200-300ms to avoid jarring flash-of-spinner.",
        "Build skeleton placeholders matching final card/row dimensions, reserving fixed heights to keep CLS near 0, and add progress text for tasks > 5s."
      ]
    },
    {
      "stepTitle": "Design Recoverable Error & Partial-Data States",
      "actions": [
        "Use inline error containers for widget-level failures so the rest of the dashboard remains usable.",
        "Preserve user-entered form data on submission failure and pair each error with a concrete next step (Retry, Edit, Contact Admin)."
      ]
    },
    {
      "stepTitle": "Verify Accessibility & Screen Reader Announcements",
      "actions": [
        "Add aria-busy='true' during loading and polite/assertive aria-live regions for async status changes.",
        "Ensure error recovery buttons and links are keyboard-focusable in logical DOM order."
      ]
    }
  ],
  "rules": [
    "Timing Thresholds: < 200ms = no indicator; 200ms-1000ms = subtle skeleton/inline spinner; > 5s = determinate progress or status message; > 15s = cancel/background option.",
    "Empty State Formula: Clear Headline (what belongs here) + Concise Benefit/Reason + Single Primary CTA.",
    "Error State Formula: Plain-Language Problem + Preserved User Input + Direct Recovery Action."
  ],
  "pitfalls": [
    "Showing an empty state illustration before data finishes fetching, causing a jarring flash before content pops in.",
    "Using a full-page error screen when only one secondary widget failed to load.",
    "Hiding the 'Retry' button or clearing form inputs when a 500 or network timeout occurs."
  ],
  "checklist": [
    "5-state UI matrix (Ideal, Empty-First, Empty-Filtered, Loading, Error) for every target view.",
    "Skeleton layout specs with exact dimensions matching loaded components.",
    "Microcopy and CTA mapping for 403, 404, 500, offline, and timeout scenarios.",
    "Accessibility checklist covering aria-live, aria-busy, and focus preservation on retry."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
