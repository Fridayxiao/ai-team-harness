---
name: codex-thread-manager
description: Use when the user asks Codex to manage, inspect, coordinate, continue, message, summarize, organize, rename, pin, archive, hand off, fork, or create Codex threads on their behalf. Operates user-visible Codex threads autonomously within the user's current request, with risk-based user confirmation. Do not use for ordinary internal subagent parallelism or simple implementation tasks.
---

# Codex Thread Manager

Manage user-visible tasks on the user's behalf: understand their state, coordinate work, carry context between tasks, organize them, and assess results. Threads, tasks, and conversations refer to the same user-visible work here.

User-visible tasks are user-owned. Internal subagents support work within a task; their use does not authorize creating separate user-visible tasks.

Choose how to act from the capabilities available at execution time and their current instructions. Verify what an operation supports before relying on it, and report unavailable capabilities honestly.

## Scope and Authorization

Establish the user's intended outcome, the target tasks, and existing authorization, including approved delegation. Continue routine work within that scope without asking for the same approval again.

Creating user-visible tasks requires explicit authorization. Organizing, archiving, forking, or handing off tasks must serve the authorized request. Preserve useful context and unresolved work when changing a task's state or ownership.

Ask when an unresolved decision affects the target, scope, ownership, priority, or authority to act. This includes conflicting task results, overlapping edits without an agreed coordination approach, or work with consequences beyond the approved scope. Explain the evidence and the specific decision needed.

## Context and Coordination

Understand each relevant task's purpose, latest result, current progress, blocker, and next useful action before directing it.

Make briefs and handoffs self-contained: include the goal, relevant context and decisions, scope, expected result, verification evidence, and stop conditions. Identify what the receiving task owns and what remains unresolved. Carry forward existing constraints and distinguish facts from assumptions.

Send follow-ups that advance the authorized work or resolve a concrete question. Before directing tasks that may edit the same files, establish ownership and an agreed way to avoid conflicting changes.

## Follow Progress and Assess Results

Follow tasks using the available capabilities. Avoid repeated notifications when nothing material changes, unless the user requested periodic updates. Claim ongoing monitoring only when a mechanism that supports it is confirmed active.

Assess delivered work against the requested outcome and available evidence. A task's completion statement alone does not establish correctness. Inspect supporting results as needed, identify remaining gaps or conflicts, and decide whether further work is warranted or a user decision is required.

## Report

Report consequential actions, results, verification limits, and decisions needed from the user. Distinguish work that was requested or started from work confirmed complete.
