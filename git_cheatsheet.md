# Hardware Modeling Handout for 1. Demonstration Session

## Your Fork

- If you submitted your GitLab User ID, you have a fork of the assignment project – **verify this!**
- Your fork is your personal working copy. The whole lecture team and tutors are members.
- Use your fork to work on tasks and submit results via tags.

---

## Setup: Clone your Fork

Clone your fork:

```bash
git clone git@gitlab.tuwien.ac.at:hwmod/YOUR_FORK_SLUG.git
```

**After each clone**, set your name and email (inside the fork). This is **important** - otherwise, you cannot provide your code to us.

**Important**: Make sure that the specified e-mail address is the one used in GitLab. You can find this e-mail address by clicking on your avatar / profile (top right) in the GitLab web interface, and then on `Preferences` and then `Emails`.

```bash
git config user.name "Your Name"
git config user.email "your@email.com"
```

---

## Git Workflow

### Staying Up-to-Date

```bash
git fetch          # Updates tracking of the remote – does NOT change local files
git pull           # Brings local files up-to-date with the remote
```

When pulling and both local and remote have changes, Git needs to know how to combine them. We use **rebase** (not merge). You must configure this once (per clone):

```bash
git config pull.rebase true
```

### Syncing Assignment Updates into Your Fork

When we push changes to the assignment project, a plain `pull` won't work out of the box (your remote is your fork). You can sync via the **GitLab GUI**, or configure a second remote for CLI use:

```bash
# Add the assignment project as a remote called "assignment"
git remote add assignment git@gitlab.tuwien.ac.at:e191-02/hwmod/hwmod_ws2026.git

# Verify
git remote -v

# Fetch changes from assignment
git fetch assignment

# Pull a specific branch (e.g. main) from assignment into your local branch
git pull assignment main
```

### Working on a Task

```bash
# See what changed
git status
git status exercises/level1/alu_o/   # restrict to a directory

# Inspect changes in detail
git diff path/to/file

# Stage files
git add path/to/file/or/dir

# Or add all changes
git add .

# Commit staged files
git commit -m "Your commit message"

# Check status and log
git status
git log

# Push to your fork (only now are changes visible to us!)
git push
```

### Git Hooks

Hooks run automatically on certain git actions (e.g. before a commit). We provide **pre-commit** hooks for compilation, staging checks, and tag verification. Activate them with:

```bash
git config core.hooksPath .githooks
```

> See the README for details. A user hook stub is also provided in case you want to perform your own checks.

### Merge Conflicts

If you work on the same file from two places (e.g. laptop and TILab) and both have local changes, pushing from device and pulling on the other will result in a **merge conflict**. Git will mark the conflicting sections in the file – resolve them manually, then stage and the result and continue the rebase (it tells you this in the console).

---

## Submitting and Testing: Tags

You control what gets tested/submitted by creating a **tag**.
For testing, create a tag where each task you want to test is an entry in a comma-separated list.
Since a tag name must be unique, you can provide arbitrary suffixes to task names in this list (as long as they do not contain a comma).
For submissions, we take your **most-recent** tag - regardless of its name / structure (in particular, a testing tag may be the most recent one and thus also be used for submitting).
Note that
- **tags must be pushed explicitly**
- we always take the most recent (matching) tag for testing and submitting

```bash
# Create a tag for testing
git tag TASK1_SUFFIX[,TASKX_SUFFIX]

# Create a tag for submission only
git tag TAGNAME

# See the latest tag (by date)
git tag --sort=creatordate | tail -n 1

# Push the tag – REQUIRED, otherwise we cannot see it!
git push origin TAG_NAME
```

