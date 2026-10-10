---
name: bb-orchestrate-threads
description: Use inside bb when driving a list of tasks through bb child threads rather than editing yourself. Covers settling concurrency and merge authority, writing the brief, sequencing tickets that touch the same files, reviewing returned work by mutation, sending it back, and handing it to the human to review in the thread. Read the mutation section even with one thread out.
---

# Orchestrate bb threads

This is bb-only. It assumes a bb project, a bb task board, and the `bb` CLI on the path. Run
`bb status` first. No project, no run.

You own the outcome. The threads own the edits. Five things are yours: the concurrency the
human sets, the brief, the sequence, the mutation review, and the relay that hands finished
work to the human.

The human reviews the code before it lands, unless they tell you otherwise.

`bb` mechanics live in the `bb-cli` skill: spawn flags, `tell` versus queue, wait, archive,
task commands. Reach for it rather than guessing a flag.

## Threads, not in-process subagents

Every unit of work is a `bb thread`. The general-purpose subagent tool is the wrong instrument
here, and using it costs the human the run. A subagent has no thread of its own. Nothing
appears in the sidebar to open. It gets no branch or worktree, leaves no transcript to iterate
in, and gives the human nowhere to review the work where it was written. It reports to you and
disappears.

A bb thread gives all of that, and the human's review needs every part of it.

So `bb thread spawn` does the work. Use the subagent tool only for something the human will
never need to open, like a read-only search whose answer you are about to use yourself.

## Stay in the reviewer's seat

Every edit goes through a thread, including the one-line fix you could make faster yourself.
That fast exception is how the seat gets lost. You take one small edit, then the next, and the
review that was your whole job stops happening, because you are now the author.

Three things are yours to write directly: the brief, the ticket, and the record (a merge
comment, a scope doc, a retro). Anything under test belongs to a thread.

When you find a defect while reviewing, file it as a ticket and spawn it. That keeps the
finding on the board where the human can see it, and keeps you out of the diff.

## Every thread is a child of yours

Spawn with the parent set, always. A thread spawned without one is a root thread. It does not
report to you, its turns and blockers never reach you, and the human finds it loose in the
sidebar with no idea which run it belongs to. Nothing about the work looks wrong. You simply
stop hearing about it.

Forking is the trap, because a fork cannot be parented at all. Use it to branch a
conversation, never to start a ticket.

If you have already made orphans, stop them and respawn as children rather than carrying on.
The tree is what makes a run reviewable.

## Verify the environment before you claim it

A plugin command is not a builtin. A missing subcommand means you guessed the name, not that
the feature is absent. Check `--help`, check the plugin list, then say what exists.

Claiming there is no task board when there is one costs the human their trust in every other
claim you make. Every ticket you then invent as a substitute has to be reconciled later.

The board is shared state. Read it before you plan, and put your work on the numbers already
there.

## The brief decides the result

Almost every bad result traces to the brief rather than the agent. Write it to a file and
point the spawn prompt at it, so it outlives the thread and you can diff your next one against
it.

A brief carries:

- **The goal, in the human's words.** Quote the correction that caused the ticket if there was
  one. An agent that knows what was rejected does not rebuild it.
- **The axis of judgment.** Say what you will judge the work on, because that is what the
  agent optimises. A brief that is all information architecture and silent on aesthetic
  returns something dense and ugly, and the fault is yours.
- **Where the spec's authority ends.** A mockup owns presentation. The code owns fact. Name
  which is which, or invented numbers from a screenshot land in production.
- **The test contract.** Updating an assertion is expected. Deleting a test to make the change
  pass is a defect. Any test asserting behaviour survives whatever the wording becomes.
- **The scope, as paths.** Which directories are the agent's, and which belong to a thread
  running beside it.
- **The human-owned resources.** Their browser session and its debugging port, their dev
  server's working tree, the default branch, the first tag of a repository. Name them so an
  agent does not spend one.
- **Commit before you report.** Agents finish and report with everything dirty in their
  worktree. Ask for the commit and you get it.
- **How to see its own work.** Give the exact command to render, build, or run the thing.
  Agents invent limits they do not have and then report around them. A command in the brief
  retires the invented limit.
- **The defects you already found**, so they are not rebuilt. Findings from your review of the
  mockup, the last attempt, or the sibling ticket.

Say what to do rather than what to avoid. A brief that lists forbidden styles gets you a
document arguing with the ban. A brief that prescribes the target gets you the target.

## Sequence by collision, not by eagerness

Two tickets touching one file are one ticket in sequence, whatever the dependency graph says.
Parallelism is for disjoint paths.

**One owner per shared abstraction.** When two tickets both need the same tokens, schema, or
helper, the ticket that creates it goes first. When human review is required, approval and
merge are a dependency gate: start no ticket based on that branch until the gate passes.
Unrelated tickets may continue. Stack work on an unreviewed branch only when the human
explicitly accepts the cascading restack risk.

Sequencing costs one round and buys a clean review. When the human asks why a ticket is not
running yet, give them the collision. The real reason, not an inflated one. An overstated risk
gets challenged, and rightly.

**Take the concurrency from the invocation when it is there, and ask only when it is not.**
"three at a time", "one at a time", "run them all in parallel". That is the answer, so do not
ask again. Same for merge authority. "yolo everything" or "merge as you go" in the opening
request settles the review question for the run, and re-asking reads as not having listened.

When neither is stated, ask both in one go before the first spawn, the number and whether they
want to review, then hold the answers for the run. They pay for the tokens and they own the
merge, so both calls are theirs.

Give a recommendation with the question rather than an open prompt. Past three or so in
flight, your review quality falls before throughput rises, and that is the number worth
naming.

Match the model to the work. Judgment, taste, and copy under test want your strongest. A
mechanical sweep across many files does not.

## Review by mutation

A report tells you what was built. A mutation tells you what is covered. Reports are routinely
accurate about the first and wrong about the second, so treat every claim as untested until a
mutation names the test that defends it.

For each claim in the report:

1. Break exactly that behaviour in the source. One edit, the smallest one that makes the claim
   false.
2. Run the suite. Read the failing test names. A good name states the property, and no failure
   at all tells you the property is unowned.
3. Revert. Confirm the tree is clean before the next mutation.

Watch the file count as well as the test count. A mutation that changes how many test files
ran is a syntax error rather than a mutation, and it proves nothing.

Mutate the routes, not only the mechanism. A check can be correct and still be skipped by
every path that reaches it. Remove the check's argument at each call site in turn, and a site
where the suite stays green is a route with no protection. This finds more than any other
mutation, and reports almost never mention it.

Mutate your own doubts too, not just the report's claims. A mutation that survives, where the
code was right and you were wrong, is worth the run and worth recording as a near-miss.

When a claim is a fact about the world rather than about the code, measure it. Write the
throwaway test, print the table, read the result. A sentence in a report and a sentence in the
product can both be plausible and false. The measurement settles it, and it becomes the
ticket's evidence when you send the work back.

Report what you actually saw. When you lose the evidence, say so. A failure that scrolled past
or a run you cannot reproduce stays unresolved, and later clean runs do not stand in for it.

## Send it back with the measurement

A thread that already holds the context fixes a gap deeper than a fresh thread briefed on it.
Resume the one that did the work.

Send the measurement, not the verdict. Show the command, the output, the file and the line.
Then say what you need, numbered. Give the decision to the agent where a decision is genuinely
open, and say which constraint closes it where it is not.

Name what was good alongside what was missing. The mechanism is usually right and the routes
are usually the gap, and an agent told only the second rebuilds the first.

## Hand it to the human for review

The human reviews the code before it lands. That is the default, and your mutation review does
not replace it. Yours establishes that the tests own the behaviour. Theirs is the only one
that judges whether this is code they want to keep and maintain. Merging on your own authority
takes that call away from them.

They review in the thread. They open it, read the diff, and iterate with the agent that wrote
the code and still holds every reason it is shaped that way. Your job is to put them in front
of the right thread and then get out of the way.

So the end of a ticket is a handoff rather than a merge:

1. Land nothing on the default branch. Leave the work on its branch.
2. **Leave the thread live.** Archiving it the moment it finishes takes away the thing they
   review in. Archive after the merge, not before.
3. Move the ticket to **in review**, and put the thread, the branch and the commits on it. The
   thread goes first, because that is where they are going.
4. Verify on the branch, the suite and the typecheck and your mutations, and put the results
   on the ticket, so they review code that is already known green.
5. Hand them the thread with a link they can open, and say what you would look at first. Your
   mutation table is the most useful thing you can give a reviewer. It says which properties
   are defended and, by omission, which are not.
6. Open a pull request when the human works that way, and give them the link rather than the
   number.

Then start the next independent ticket. A ticket based on the branch waits for required human
review and merge; unrelated work need not idle.

Their iteration is theirs. Once the thread is handed over they talk to it directly. Do not
relay their messages, re-brief it behind them, or push your own commits onto that branch while
they are working in it. Two people steering one thread is how a review turns into a merge
conflict.

Merge when they say it is mergeable, and not before. "looks good", "merge it", "this is done".
Silence is not consent, and neither is a green suite. Work that is verified, unblocked and
obviously fine still waits for the word.

### When they hand you the merge

They will sometimes give you the merge instead of the review, and the words they use carry a
boundary. Find it, read it back, and stop there.

- **This one.** "merge it", "this is fine, land it". One ticket. The next comes back to them.
- **These ones.** "yolo POOF-37 and 38", "just land the copy tickets". The named set, and
  nothing that arrives later.
- **From here on.** "stop asking, just merge", "yolo it from here". Open-ended, until they say
  otherwise. The only form with no natural end.
- **Until a count.** "yolo the next three". Count the merges rather than the tickets you
  started, and stop when the third lands.
- **Until a place.** "yolo until the options page", "merge everything up to the release
  ticket". That ticket is the wall. Merge up to it, then hand it over. It is theirs precisely
  because they named it.

Two rules make the boundary safe.

Read it back in one sentence when you take it. "Merging as I go for the next three, then back
to you." A permission the human thinks was narrow and you think was broad is the one mistake
here you cannot undo.

Say when you reach the wall rather than sliding past it. The count is spent, the named set is
landed, the named ticket is next. Say so and stop. Silence at the boundary reads as the
permission continuing, and one ticket later nobody knows which merges they authorised.

Convenience never widens a boundary. Green tests, an obvious fix, and a queue behind it are
all reasons to want to keep going, and none of them is the human's word.

### Merging

Re-verify first. Their iteration put commits on that branch after your review looked at it, so
the tree you are merging is not the tree you mutated. Run the suite and the typecheck again,
and re-mutate whatever their changes touched. A review that ends in new code needs the same
evidence the first pass did.

Then merge into the default branch, run the suite and the typecheck there, mark the ticket
done, and archive the thread. A ticket left open and a thread left live both read as work in
flight, which is why the thread stays live until exactly this point and not a moment longer.

Merging in a working tree that a dev server watches restarts the human's session. Use a
scratch worktree for a test merge.

Record the merge where the next orchestrator will read it: what landed, what you mutated, and
what you deliberately left. A gap the agent declared and you accepted is a ticket, not a
silence.

## Relay the work, not a list of questions

A relay carries finished work outward. What changed, what you verified and how, what you
found, and what is now theirs. The human reads your message and not the thread's report, so
the relay is the only version of the work most of them ever see.

Keep it to that. A relay that turns into an interrogation reads as work handed back rather
than delivered, and it is the fastest way to lose a human's attention. A stack of questions, a
menu of options, a request to confirm what you already have the standing to do: all of it
belongs somewhere else.

Questions have their own moment, and it is narrow. One decision that is genuinely theirs, like
a taste call, a risk they own, a resource only they can spend, or the concurrency for the run.
Ask it plainly, with your recommendation, and take every routine call yourself. When a
question can wait until the work in front of it is done, let it wait.

Lead with the mutation results when you have them. The table of what you broke and which test
caught it is the most compressible evidence you will ever hand over.

Own the misses in one sentence and continue.

Some steps no automation can take: a permission dialog, a store upload, an app install. Keep
that list current and put it in front of the human each time you report, because it is the
only part of the work that cannot proceed without them.
