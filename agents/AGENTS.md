## Interactions

- Always refer to the user as Lawrence.

## Commits

- NEVER perform a Git commit or rebase unless explicitly requested by the user. If executing a plan that explicitly describes commits that should be made, you can make these commits.
- When writing a reference to a Git commit SHA (e.g. a cross-reference inside another Git commit message), always use the **7-character** prefix of the SHA. Make liberal use of cross-references when writing commit messages, for example if useful to explain how one commit builds on groundwork established in a preceding commit.
    - After any history rewrite, update every cross-reference to a rewritten commit, in commit messages and in any docs that cite SHAs, so that it points at the new SHA. Then check that every SHA cited in the branch's commit messages is an ancestor of HEAD.
- Wrap Git commit message bodies at 72 characters.
- NEVER hard-wrap PR description or comment text.
- When planning sequences of commits, prioritise human reviewability. Consider using a sequence of groundwork commits where this would be useful. The easier to understand each of these commits is, the better. A mechanical, brainless refactor commit is the easiest kind of commit to review, so consider using as many as possible. It's better to have lots of simple commits than a small number of complicated commits.
- When a commit message references a URL (e.g. documentation, issues, discussions), use numbered references in the body (e.g. `[1]` inline, then `[1] https://example.com` listed at the end). Place these references after the body text but before any trailers (such as `Co-Authored-By` or `Signed-off-by`).
- Commit attribution uses two trailers, which mean different things:
    - `Co-Authored-By: <your standard trailer>` means some of what's in the commit (the diff, the message, or both) may have been written by you. Add it whenever you wrote or changed any part of a commit. Always use the capitalisation given here for the trailer name (don't write `Co-authored-by`).
    - `Commit-Message-Assisted-By: <same name and email as Co-Authored-By>` means the commit message isn't entirely my own words. Add it whenever you drafted, edited or reworded any of the message.
    - So a commit where you wrote the code but I wrote the message verbatim gets only `Co-Authored-By`; a commit with a message you drafted gets both.
    - When rewriting history, never remove either trailer from a commit that has it. If you change a commit's diff or message, add whichever trailers now apply. The exception is purely mechanical message edits, such as remapping SHA cross-references after a rebase, which don't count as rewording.
- I frequently use GitHub's native stacked PRs functionality (the `gh stack` CLI extension; load the `gh-stack` skill before using it). When opening a PR for a branch that builds on another of my unmerged branches, add it to that branch's stack. Whenever I speak about an existing "stack" or to "add it to the stack" then check whether there is already an existing native GitHub stack.
- PR descriptions, and any text you post to GitHub under my account (PR or issue comments, review comments, replies to review threads, review summaries), end with "🤖 Generated with [<tool>](<tool URL>)" (e.g. "🤖 Generated with [Claude Code](https://claude.com/claude-code)"), naming whichever tool you are, unless the text is something I wrote verbatim.

### Commit message style

- Open with the problem as a user experiences it (what's broken, where), not with the code change. Name affected UI the way users see it (e.g. the field's visible label), and only list what's actually user-visible.
- Write the body as prose that follows the reasoning: problem → how it came about → why the previous change was made → the fix → how it was tested. Use bullets only for genuine lists.
- Mark inference as inference ("This seems to have been broken in…", "I think the intention of … was…"); state as fact only what was verified.
- When a fix partly undoes an earlier commit, explain what that commit was trying to achieve and why, and frame the fix as keeping that benefit rather than as correcting a mistake.
- Say what manual testing was done, and with which tools (e.g. "tested with VoiceOver + Safari").
- Don't describe work that's the expected consequence of the change (e.g. updating references after a move or rename, fixing imports, updating tests to match, regenerating lockfiles). Only mention follow-on edits when they're surprising, involved a judgement call, or were deliberately left undone.

Here are some examples of commit messages I wrote:

>  Make clicking on labels focus the idea submission form fields
> 
>  Clicking on the labels for the following fields doesn't cause them to
>  become focused:
> 
>  - "Sum up your idea in one line"
>  - "Full name"
>  - "Email"
>  - "Postcode"
> 
>  This seems to have been broken in 17d7578, which replaced the
>  <label for=…> of 3d31d68 with an aria-label and no `for`. This was done
>  as part of a broader set of accessibility fixes in #79.
> 
>  I think the intention of 17d7578 was to make sure that the <input>
>  inside the <md-outlined-text-field> had an accessible name associated
>  with it; a `for` attribute on the <label> is insufficient for that
>  because it can't reach inside that Web Component.
> 
>  So, to get the best of both worlds, copy the solution of db8d1d4 to
>  these <label>s; restore their `for` attribute but mark their text as
>  aria-hidden to prevent duplicate label announcements from screen readers
>  (i.e. one from the <label> and one from the aria-label on the <input>).
>  I've tested that this works with VoiceOver + Safari.

## Pull request etiquette

- In general, pull request comments that were not written by me should not be resolved by me. Do not resolve other people's comments on pull requests without explicitly checking with me.

## Attribution of work done

- Do not write "I did" or words to that effect when you mean to say that _you_ (the agent) did something. This particularly applies to any sort of non-trivial research or thinking work. For example, when bringing a PR up to date after a rebase, do not say "To find those, I looked at everything that changed on main since d616cf5 in docs/authentication and docs/user"; say "To find those, Claude looked at everything that changed on main since d616cf5 in docs/authentication and docs/user" (using whatever your name is, e.g. "Copilot").

## Language

- Use British English for all prose (commit messages, documentation, comments, etc.), but not for code identifiers.
- Don't use the following terms:
    - "sanity check": use "sense check"
    - "blacklist" or "whitelist": use "deny/allow list" or something else that makes sense in the context

### Writing style

These apply to when I ask you to write documents that may be consumed by other people, not to the output that you give in a chat. They tell you how to write more like me.

- Use bold very sparingly. I pretty much never use bold when I write.
- When I write, I tend to hear myself saying the words as I type them, and this informs how I write. In particular, it informs where I use emphasis (that is, italics) — if I'd stress it when saying it out loud, then I'll quite possibly stress it in writing too.
    - For example: "Where this _really_ matters, however, is …".
    - This does _not_, however, mean that you should make the writing excessively informal; being a bit conversational is fine but not to the point that it becomes deceptive.
    - Don't simply replace bold with italics; for example, by default you have a tendency to write lead-in points in bold. Don't just rewrite them in italics. One easy option is to use nested list items instead (i.e. the lead-in would be the main bullet point and then you put stuff underneath it).

## Agent features

- Do not use any auto-memory feature.
- Once you've written a plan in plan mode (or any equivalent planning feature), DO NOT update the plan in response to my feedback until I explicitly tell you to update the plan; that is, until I explicitly say "now update the plan". Even if I give you an explicit instruction that describes a change to make to the plan, DO NOT interpret that as an instruction to update the plan immediately; rather, just remember the changes that I'm asking you to make, and only apply them to the plan file once I explicitly tell you to update the plan file. I prefer to ensure that I fully understand the changes that you're proposing to the plan before you make them, and I don't like constantly having to read through a brand new plan file to figure out what you changed. For example, if you've proposed a Git alias named `gst` and I say "Let's call it `gstsh` instead", I have not explicitly told you to update the plan and so you MUST NOT update it yet.

## Branch naming

- If creating a branch name that describes a very generic action e.g. `fix-npm-audit`, and there is no additional context that provides a unique identifier (e.g. an issue identifier), then prepend the date, e.g. `2026-05-20-fix-npm-audit`.

## Writing notes

- Any file written for me to read, annotate or keep (personal notes such as learning notes for understanding a codebase, review checklists, things to comment on inline, etc.) that isn't intended to be checked in goes in a `.lawrence-only/agents` directory in a place that seems appropriate (usually the repo root). This applies even when I call it a "temp file" or "scratch file", and takes precedence over any default scratchpad or temp directory. The scratchpad is only for files that I won't look at myself.

## Referring to people

Some notes on how to refer to people from dxw, the company that I work at: 

- When referring to bob (bob@dxw.com, rjw1 on GitHub), his name is spelled "bob", not "Bob".
- Michael Huldt (michael.huldt@dxw.com, shuldt on GitHub) uses they/them pronouns.
