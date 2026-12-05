# Decisions

Newest last. Each records what was decided, by whom, and why; a later Decision supersedes rather than edits one.

## Decision 1: A review lives with the code

Decided by Darrion on 2026-10-25. The unit of review is a change: a range of commits, its claim, findings pinned
to lines, and verdicts. The diff is git itself (the landing's merge commit, `git diff <merge>^1 <merge>`). The
claim is the merge commit's message. Findings and verdicts are git notes on the reviewed commit (the merge's
second parent, since a review's lines refer to it), one `file:line: text` per line, the format the CLI, editors'
quickfix and problem matchers, grep and CI already read. Tools such as `agent-verdict`, an nvim view or a
forge mirror are views and writers over that data, not its home.

Why: the review record lived only in `$AGENT_RUNS` (manifests and session JSON), host-local, deleted on retire
and apart from the code, so no tool could hook into it and Darrion had no way to inspect a landing before
judging it. A forge's pull request holds the same bundle but puts the record on a corporate service and makes
review an online step; keeping it in git is local-first and travels with the repository
(`~/Products/meta-analysis/PRINCIPLES.md`, Anti fascism, Simple design). Considered: git-appraise, which also
stores reviews in git notes, but its last dated release is from 2020; and git-bug (Darrion, 2026-10-25), a live local-first
tracker in git with GitHub and GitLab bridges, which holds issues and identities but no reviews or line-anchored
comments yet (its author has said pull requests are next; unconfirmed). If git-bug gains reviews, revisit: it
would be a local-first forge we need not build. Costs: notes need their own push refspec,
and GitHub does not display them.

## Decision 2: A review is an append-only conversation; the landing records what happened

Decided by Darrion on 2026-10-25, refining Decision 1. Notes hold no state. Each record is written once, on the
commit it is about: a review on the commit it reviewed, a fix round's report on the commit it produced, a
verdict on the landed commit (a later verdict appends). A finding's state (open, fixed, overruled, deferred) is
derived by reading that thread, never stored. What ultimately happened is written once, at landing, as git
trailers in the merge commit message, where `git log` and every clone and forge show it:
`Finding-Fixed: <commit> <finding> (<severity>)`, `Finding-Open: <finding> (<severity>)`, and
`Agent-Workspace: <id>`; a verdict note may add `overruled:` and `deferred: <free text>`. The sandbox treats
"deferred" as opaque text, so it works without ClearHead; a facilitator or steward may write an action's alias
there. Commits follow Conventional Commits (meta-analysis DECISIONS.md, 2026-10-25), and this repo owns and
documents these trailer keys.

Why: Decision 1's note held the newest review's findings, which fix rounds then made stale (the first landing to
write one, cffd8de, listed a blocking finding fixed two sessions later). A record of what was said stays true; a
status beside it goes stale. Darrion: "yes on append only conversations but we have to have somewhere for exactly
this 'what ultimately happened?' ... i dont want to couple too tightly to clearhead so that sandbox can work on
its own".

## Decision 3: The conversation is one note on the landed commit

Decided on 2026-10-25 by the facilitator, at Darrion's delegation ("you tell me what do we think for the design i
could go either way"); amends Decision 2. The host writes the whole review conversation at landing as one note
(refs/notes/review) on the landed commit, from the session records it holds: each review with its findings and
their ids, each fix report with the ids it fixed or declined, in session order. Verdicts append to
refs/notes/verdict on the same commit. The merge trailers name outcomes without commit hashes:
`Finding-Fixed: <id> <what> (<severity>), by session <n>`, `Finding-Open: <id> <what> (<severity>)`. Records are
still append-only and finding state is still derived; only "each record on the commit it is about" is dropped.

Why: anchoring each record on its own commit meant deciding which commit from what agents recorded, which then had
to be validated (an agent could otherwise attach permanent, pushed notes to any commit), and the validation grew
past what Darrion can review. The anchoring bought exact line numbers on a commit nobody checks out: a landing is
reviewed at the landed code, and the review that says "land" usually read it. One host-chosen commit has nothing
to forge. Cost: a finding from an early review points at lines that later fixes may have moved.

## Decision 4: Feedback goes on the bundle, on single findings, or both

Decided by Darrion on 2026-10-26. A landing's verdict (agree or disagree with the review, with an optional note)
stays the call that closes it. Feedback on a single finding is optional and keyed by its id:
`agent-verdict <ws> --on 2#1 --agree|--disagree|--note <text>`. It appends to the same verdict note on the landed
commit as `# finding <id>: <judge> agrees|disagrees|comments (<time>)`, followed by an optional `note:` line, and
leaves the landing waiting for its verdict.

Why: a bundle holds findings Darrion agrees with and findings they don't, and a blanket call can't say which.
Darrion: "i could just agree but i might agree or disagree with the bundle with extra comments so you know why
then if im being really good i might leave comments on the individual pieces".

## Decision 5: Tests and code come from separate sessions, each limited to its own files

Decided by Darrion on 2026-10-31. Where possible, one session writes tests and another writes code, and each may
edit only its own paths; a third group of files (the gate, lint config, role definitions) belongs to neither.

Why: perspective, as much as test quality. An implementer can say "these tests are a bad fit" and a tester can say
"this is untestable"; limiting their files makes asking the easy path instead of changing things directly or
commenting out offending code ("more to encourage them to ask question and make requests"). `agent-ask` is how they
ask.

How, by the facilitator: a project declares its paths; the host reads them from outside the writable workspace and
checks each session's commits at landing, because projects such as srr keep tests beside source, so read-only mounts
cannot express this. Implementation is =session-roles, trialled on one real change first.

Amended by Darrion on 2026-12-05: within one session, tests and code go in the same commit. Each commit is one small
change with its tests, green at the gate, with a Conventional Commits subject; tests-first is the order of work, and
the commit message says how the new tests were seen to fail. Why: we rarely run separate test and code sessions, and
inside one session the commit-level test lock gave no second perspective while contradicting "every commit passes
the gate" (four stopped or nearly stopped fix sessions on 2026-12-05). The lock between separate sessions, where this
decision's perspective comes from, stays: =tests-lock-by-session. Darrion: "lets just have tests and code committed
together but just try to keep the changes small".

## Decision 6: A continuous improvement role, at two scopes

Decided by Darrion on 2026-10-31. A role asks of CI, tests, tools and source "is there a better way? are things
misconfigured or misoptimized?", and owns the third group of files in Decision 5. A strictly scoped run looks at a
single piece; the wider one is the steward of the meta-analysis repo. The philosopher keeps watching the facilitator.

Facilitator's conditions: anything that loosens or removes a check goes to Darrion, and proposals are scored on
whether they were accepted and saved anything, so the role can shrink.

## Decision 7: The wider improvement role goes to the philosopher

Decided by Darrion on 2026-10-31; supersedes Decision 6's placing of the wider role with the meta-analysis steward.
That steward is the orchestrator (meta-analysis `ORCHESTRATOR.md`), and an orchestrator should not judge the workflows
it runs. The philosopher takes the wider question. A scoped run still looks at a single piece, and Decision 6's
conditions stand.

## Decision 8: Show what still needs the human, not the whole history

Decided by Darrion on 2026-11-01. `agent show <workspace>` prints only the newest non-human bundle verdict
block in `refs/notes/verdict` on the landed commit: the facilitator's or orchestrator's landing note, including
its header and recorded outcomes. Newest means last in the append-only conversation, across both non-human
judges, not the manifest's latest value for one judge. Human verdicts and per-finding comments do not supersede
that summary. Without a non-human landing verdict, show only the `Finding-Open` trailers; without those, print
nothing. Thus a landing without a steward note cannot hide its open findings.

`agent show --all <workspace>` preserves the previous full-thread output byte-for-byte, including quickfix
paths resolved to the local checkout. Both views accept `-` for a workspace selected from `--pending` on stdin.
The default is also the short view in editor picker previews and quickfix; no editor flag change is needed.
This changes only presentation, not verdict recording, append-only notes, or the human-only pending list.

Why: Darrion asked for "only active stuff you need from me not the ones that were already fixed or that can
just be thrown to a fix agent". The full thread on 20261031-223325 showed eight findings with none needing
them. The steward already records the landing summary; showing that avoids inventing a second finding-state
model while retaining the entire conversation behind `--all`.

## Decision 9: No host commit lock

Darrion, 2026-11-09: "we have git, there is no good reason we need a lock on the repo". The pre-commit hook,
`agent-doctor --install-hooks` and the README's Host commit guard are gone. A host commit made during a run merges
with the landing (tested in `land.test.sh`); a conflict in a file both sides touched stops that landing for a human.
`agent-status --held` stays as information (`test/held.test.sh`). Why: the hook refused the facilitator's platform
commits twice in one day while landings had already merged cleanly onto a moved host. The lasting fix for `.actions`
conflicts is `=semantic-merge` in platform, not a lock.
