<#
.SYNOPSIS
PowerShell runner for standalone skill repository uxd-empty-loading-error-states.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/uxd-empty-loading-error-states'
)

$ErrorActionPreference = 'Stop'
$SkillId = '280'
$SkillSlug = 'uxd-empty-loading-error-states'
$RepoUrl = 'https://github.com/vbc-official/uxd-empty-loading-error-states.git'

$RequiredInputs = @(
    @{ Field = 'Screen / Component Scope'; Detail = 'Target view, widget, or async workflow being specified.' },
    @{ Field = 'Failure & Latency Modes'; Detail = 'Expected network timeouts, 403 permission errors, 404 missing resources, validation errors, and rate limits.' },
    @{ Field = 'Empty Scenarios'; Detail = 'Distinction between first-time user onboarding, user-cleared lists, and zero-match search/filters.' },
    @{ Field = 'Recovery Capabilities'; Detail = 'Available actions such as retry, undo, clear filters, request access, or offline queue.' }
)
$Checklist = @(
    '5-state UI matrix (Ideal, Empty-First, Empty-Filtered, Loading, Error) for every target view.',
    'Skeleton layout specs with exact dimensions matching loaded components.',
    'Microcopy and CTA mapping for 403, 404, 500, offline, and timeout scenarios.',
    'Accessibility checklist covering aria-live, aria-busy, and focus preservation on retry.'
)

$WorkflowSteps = @(
    @{ Step = 'Map the Complete State Matrix'; Actions = @('Enumerate all non-ideal states for the screen: initial empty, zero-results, loading (<300ms vs. >300ms vs. >10s), partial failure, and full failure.', 'Define state transition triggers (e.g., retry button, filter reset, background polling).') },
    @{ Step = 'Design Actionable Empty States'; Actions = @('For first-use empty states, explain the value of the feature in one sentence and provide a single primary CTA (plus optional sample data/template).', 'For zero-search or zero-filter states, display active criteria and provide a one-click ''Clear all filters'' button.') },
    @{ Step = 'Specify Loading Thresholds & Skeleton Geometry'; Actions = @('Suppress loaders for requests under 200-300ms to avoid jarring flash-of-spinner.', 'Build skeleton placeholders matching final card/row dimensions, reserving fixed heights to keep CLS near 0, and add progress text for tasks > 5s.') },
    @{ Step = 'Design Recoverable Error & Partial-Data States'; Actions = @('Use inline error containers for widget-level failures so the rest of the dashboard remains usable.', 'Preserve user-entered form data on submission failure and pair each error with a concrete next step (Retry, Edit, Contact Admin).') },
    @{ Step = 'Verify Accessibility & Screen Reader Announcements'; Actions = @('Add aria-busy=''true'' during loading and polite/assertive aria-live regions for async status changes.', 'Ensure error recovery buttons and links are keyboard-focusable in logical DOM order.') }
)
$Rules = @(
    'Timing Thresholds: < 200ms = no indicator; 200ms-1000ms = subtle skeleton/inline spinner; > 5s = determinate progress or status message; > 15s = cancel/background option.',
    'Empty State Formula: Clear Headline (what belongs here) + Concise Benefit/Reason + Single Primary CTA.',
    'Error State Formula: Plain-Language Problem + Preserved User Input + Direct Recovery Action.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Designing Helpful Empty, Skeleton Loading, and Recoverable Error States'
            Category = 'UI/UX & Design Systems'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
