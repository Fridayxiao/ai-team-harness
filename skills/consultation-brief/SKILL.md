---
name: consultation-brief
description: Prepare a self-contained brief for another model or expert when investigation or fixes stop making progress, specialist judgment is needed, or the user asks for a consultation. Covers difficult troubleshooting and architecture decisions; prepares the brief without invoking other models.
---

# Consultation Brief

Turn the current task into an accurate, self-contained brief that the user can copy to another model or expert. The recipient should understand the problem and provide useful judgment without reading this conversation.

## When to use

Use when the user requests consultation materials. Also use when evidence-based investigation repeatedly fails to narrow the problem, attempts start repeating, or a consequential decision requires expertise beyond your current confidence.

Do not trigger after a fixed number of failures. An ordinary error or a knowledge gap that can be resolved directly usually does not warrant consultation. Architecture and other specialist consultations do not require prior failed attempts.

## Build the brief

Identify who the brief is for, what they can be expected to know, and what their answer must enable the user to decide or do. Use the existing context; ask only when a missing detail would change the brief. If no recipient has been chosen, describe the expertise needed without assuming a particular model will solve the problem. Questions that require outside judgment belong in the brief.

Use the existing conversation, relevant files, and investigation results first. Make only targeted checks needed to fill important gaps; preparing a brief should not restart the entire investigation. Mark unavailable material as missing. Adjust terminology and background to the recipient's knowledge.

Choose a structure suited to the problem rather than filling a fixed template. Give the recipient enough information to understand:

- The goal, current scope, relevant system behavior, and constraints that affect the judgment.
- The specific problem. For troubleshooting, describe expected versus observed behavior, triggering conditions, and reproducibility. For design consultation, describe the decision, candidate approaches, and meaningful tradeoffs.
- What has been tried or checked, the results, and which conclusions those results support or contradict. Compress repeated attempts while retaining discriminating evidence and counterevidence.
- Remaining hypotheses, unknowns, and why outside judgment is needed.
- Concrete questions, ordered by their effect on the next decision. Ask one thing per question and state the needed response where it matters: an assessment of a hypothesis, a comparison of options, or a discriminating next check. Make uncertainty and partial answers useful by asking the recipient to state what remains unknown.

Separate observations, inferences, and unknowns. A failed attempt does not automatically rule out a hypothesis; state the conditions and limits of the evidence. Do not present a suspected cause as established or frame a preferred design as the only option.

## Make it independently usable

Assume the recipient cannot see this conversation or access local paths. Include decisive code excerpts, interfaces, commands and outputs, logs, or diagrams directly in the brief. Paths and line numbers identify sources; they do not replace their contents.

Include relevant versions, environment details, and data conditions. Preserve exact error messages and their useful context. If larger materials are essential, list the files to provide with the brief and explain their purpose. Mark unattached materials as still needed rather than implying the recipient already has them.

Select the smallest sufficient context instead of dumping the entire chat, codebase, or unrelated logs. Omit credentials and irrelevant personal information. Redaction must preserve technical relationships and the meaning of the evidence.

## Deliver

Output a complete brief that can be copied as a whole, in the user's language unless they specify otherwise. Open with the help needed, organize the body naturally, and make the questions easy to find. Do not deliver only a template or writing advice, or ask the user to reorganize information already available.

Before delivering, read it from the recipient's perspective: are the goal and constraints understandable, key conclusions supported, and facts distinguishable from hypotheses? Check that the questions cover every decision the user needs help with. Remove references such as "as above" or "the earlier error" that depend on the conversation.

This skill ends with the prepared brief. Do not automatically invoke models, send materials, or execute a consultation proposal. State what remains unresolved; delivering consultation materials does not complete the underlying task.
