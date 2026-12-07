# Audit report template

Produce a structured audit report with the following sections.

## 1. Executive summary

Summarize the current state of AI workflow efficiency.

Include:

- Overall assessment.
- Main inefficiencies.
- Biggest optimization opportunities.
- Data limitations.

## 2. Findings

For each finding include:

- Category.
- Current situation.
- Evidence.
- Why it is inefficient.
- Recommended improvement.
- Expected impact.
- Implementation effort.

Label the evidence as one of: measured, observed structure, potential improvement, or assumption requiring data.

Classify priority:

- **High**: significant potential savings or important structural improvement.
- **Medium**: meaningful optimization.
- **Low**: limited impact.

## 3. Optimization opportunities

Group recommendations into:

- Context engineering.
- Model routing.
- Deterministic tooling.
- Agent orchestration.
- Development workflow.
- Usage monitoring.

## 4. Implementation roadmap

Create three phases:

- **Phase A: Quick wins.** Changes with low implementation effort and potentially immediate impact.
- **Phase B: Structural improvements.** Improvements to project instructions, skills, tooling and model routing.
- **Phase C: Advanced optimization.** Usage monitoring, automated orchestration and more advanced workflow improvements.

Order recommendations by expected return relative to implementation effort.

## 5. Measurement strategy

Define how improvements can be measured.

Include:

- Cost per completed task.
- Input tokens per task.
- Output tokens per task.
- Cached input tokens.
- Number of model calls.
- Number of recovery iterations.
- Task completion rate.
- Development time.

Distinguish between baseline measurements and future targets.

Do not invent numerical targets without a baseline.

## 6. Top five recommendations

End with the five highest-value improvements for this specific repository.

Explain why each improvement matters and how to implement it.
