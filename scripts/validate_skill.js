#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
