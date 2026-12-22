export const meta = {
  name: 'forge-review-verify',
  description: 'Independent multi-reviewer code review with adversarial verification: specialist reviewers find issues in parallel, then separate verifier agents try to disprove each finding; only confirmed findings are reported.',
  phases: ['Review', 'Verify'],
}

// args: { base?: string, spec?: string, ui?: boolean, db?: boolean }
const base = (args && args.base) || 'main'
const spec = (args && args.spec) ? `The spec is at ${args.spec}; read it.` : 'Look for a matching spec under .forge/specs/.'

const findingSchema = {
  type: 'object',
  required: ['findings'],
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        required: ['severity', 'location', 'problem', 'fix'],
        properties: {
          severity: { type: 'string', enum: ['blocker', 'major', 'minor', 'nit'] },
          location: { type: 'string' },
          problem: { type: 'string' },
          evidence: { type: 'string' },
          fix: { type: 'string' },
        },
      },
    },
  },
}

const reviewers = [
  ['code-reviewer', 'correctness, design fit, data access, maintainability, tests, performance'],
  ['security-auditor', 'broken access control, tenant isolation, injection, secrets, SSRF, uploads, abuse; give an exploit scenario as evidence'],
]
if (args && args.db) reviewers.push(['database-engineer', 'schema, migrations safety, indexes, constraints, RLS, query plans'])
if (args && args.ui) reviewers.push(['ux-evaluator', 'user journeys, visual quality, states, mobile, accessibility, performance (use the screenshot script)'])

phase('Review')
const reviews = await pipeline(reviewers, ([role, focus]) =>
  agent(
    `You are the saas-forge ${role}. Read and follow your full instructions in .claude/agents/${role}.md (references in .claude/skills/forge-saas-patterns/references/, scripts in .claude/forge/scripts/). ` +
    `Review the changes on this branch: run \`git diff ${base}...HEAD\` and \`git diff\`. ${spec} ` +
    `Focus: ${focus}. Do not modify any files. Return every real finding with file:line location and concrete evidence.`,
    { label: role, schema: findingSchema },
  ),
)

const all = []
reviews.forEach((r, i) => {
  if (r && r.findings) r.findings.forEach(f => all.push({ ...f, reviewer: reviewers[i][0] }))
})
const serious = all.filter(f => f.severity === 'blocker' || f.severity === 'major')
const rest = all.filter(f => !(f.severity === 'blocker' || f.severity === 'major'))
log(`${all.length} findings, ${serious.length} blocker/major to verify`)

phase('Verify')
const verdictSchema = {
  type: 'object',
  required: ['verdict', 'reason'],
  properties: {
    verdict: { type: 'string', enum: ['confirmed', 'refuted', 'uncertain'] },
    reason: { type: 'string' },
    adjustedSeverity: { type: 'string', enum: ['blocker', 'major', 'minor', 'nit'] },
  },
}
const verdicts = await pipeline(serious, f =>
  agent(
    `You are an independent skeptical verifier. A reviewer (${f.reviewer}) reported this ${f.severity} finding:\n` +
    `Location: ${f.location}\nProblem: ${f.problem}\nEvidence: ${f.evidence || '(none)'}\n\n` +
    `Try hard to DISPROVE it: read the code at that location and every relevant caller, middleware, policy, ` +
    `schema and test (\`git diff ${base}...HEAD\` shows the change). If it is real, say confirmed and why; ` +
    `if the code already handles it, say refuted and point to the file:line that handles it; if you cannot tell, say uncertain. ` +
    `Do not modify files.`,
    { label: `verify ${f.location}`, schema: verdictSchema },
  ),
)

const confirmed = []
const refuted = []
serious.forEach((f, i) => {
  const v = verdicts[i]
  if (!v) { confirmed.push({ ...f, verification: 'unverified (verifier failed)' }); return }
  if (v.verdict === 'refuted') refuted.push({ ...f, verification: v.reason })
  else confirmed.push({ ...f, severity: v.adjustedSeverity || f.severity, verification: `${v.verdict}: ${v.reason}` })
})

return { confirmed, minorAndNits: rest, refuted, counts: { total: all.length, confirmed: confirmed.length, refuted: refuted.length } }
