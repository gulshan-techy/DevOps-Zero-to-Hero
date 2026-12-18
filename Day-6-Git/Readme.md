# Day 06: Git Fundamentals (Version Control)

> Part of my **DevOps Zero to Hero** journey with [TrainWithShubham](https://www.youtube.com/@TrainWithShubham) (instructor: Shubham Londhe).
> Today was **Git only**. GitHub (remote repositories, push, pull, pull requests) is the next topic.

![Day](https://img.shields.io/badge/Day-06-blue) ![Topic](https://img.shields.io/badge/Topic-Git-orange) ![Learning](https://img.shields.io/badge/Learning-In%20Public-green)

---

## Table of Contents

1. [What is Git?](#1-what-is-git)
2. [Who created Git, when and why](#2-who-created-git-when-and-why)
3. [Why do we need version control?](#3-why-do-we-need-version-control)
4. [Install and first-time setup](#4-install-and-first-time-setup)
5. [The three areas of Git](#5-the-three-areas-of-git)
6. [Core commands with use cases](#6-core-commands-with-use-cases)
7. [Branching and merging](#7-branching-and-merging)
8. [Hands-on lab (with real output)](#8-hands-on-lab-with-real-output)
9. [Undo cheat sheet](#9-undo-cheat-sheet)
10. [Other commonly used commands](#10-other-commonly-used-commands)
11. [Good habits and best practices](#11-good-habits-and-best-practices)
12. [master vs main](#12-master-vs-main)
13. [Troubleshooting table](#13-troubleshooting-table)
14. [Cheat sheet](#14-cheat-sheet)
15. [Key takeaways](#15-key-takeaways)
16. [Revision questions](#16-revision-questions)
17. [What's next](#17-whats-next)

---

## 1. What is Git?

**Git** is a free, open-source **distributed version control system (VCS)**. It records the history of your files so you can:

- See **what changed, when and who changed it**
- **Go back** to any earlier version
- Work on **new ideas in separate branches** without breaking the working code
- **Collaborate** with many people on the same code base

Git works on **your own machine**, even without internet. That is what "distributed" means: **every clone contains the complete history**.

| | Git | GitHub (next topic) |
|---|-----|---------------------|
| What | The version control tool | A website/service that hosts Git repositories and adds collaboration features |
| Where it runs | Your computer | In the cloud |
| Needs internet? | No (for local work) | Yes |

---

## 2. Who created Git, when and why

- **Creator:** Linus Torvalds, the creator of Linux.
- **First release:** **7 April 2005.**
- **Why:** The Linux kernel team had been using a proprietary tool called **BitKeeper** since 2002. In 2005 its **free licence for Linux kernel development was revoked**. Existing open tools did not meet the kernel's needs (speed, integrity, many parallel branches, distributed work), so Linus wrote a new one.
- **How fast:** The first working version came together in just a few days. It is commonly said that he wrote it in about **10 days**.
- **Since July 2005,** the project has been maintained by **Junio Hamano**.

**Design goals:** speed, data integrity, support for distributed and non-linear workflows (thousands of parallel branches), and the ability to handle huge projects like the kernel.

---

## 3. Why do we need version control?

Without version control:

```
project_final.zip
project_final_v2.zip
project_final_v2_REAL_final.zip
project_final_v2_REAL_final_sendThis.zip
```

| Problem | How Git solves it |
|---------|-------------------|
| "Who changed this line, and why?" | Every commit stores author, date and message |
| "It worked yesterday, now it is broken" | Compare versions and go back |
| Two people edit the same file | Branches and merging |
| Fear of experimenting | A branch is a safe sandbox |
| Lost laptop, lost work | Distributed copies (and a remote, next topic) |
| No release history | Tags mark versions |

**Why this matters for DevOps:** application code, **infrastructure code (Terraform)**, **scripts**, **Kubernetes manifests** and **CI/CD pipeline files** all live in Git. Git is the starting point of every pipeline.

---

## 4. Install and First-Time Setup

### Install

| OS | Command |
|----|---------|
| Ubuntu / Debian | `sudo apt-get update && sudo apt-get install -y git` |
| RHEL / Amazon Linux / Fedora | `sudo dnf install -y git` (older systems: `sudo yum install -y git`) |
| macOS | `brew install git` |
| Windows | Installer from git-scm.com |

```bash
git --version
```

### Tell Git who you are (once per machine)

```bash
git config --global user.name  "Gulshan"
git config --global user.email "your@email.com"
```

Every commit stores this name and email. **If you skip it, your first `git commit` fails** with *"Author identity unknown. Please tell me who you are."*

### Useful config

```bash
git config --global init.defaultBranch main    # name of the first branch in new repos
git config --global core.editor nano           # editor for commit messages
git config --list                              # show all settings
git config user.name                           # show one value
```

| Level | Flag | Stored in | Applies to |
|-------|------|-----------|------------|
| System | `--system` | `/etc/gitconfig` | All users |
| Global | `--global` | `~/.gitconfig` | Your user, all repos |
| Local | (default) | `.git/config` | One repository only |

Local overrides global, global overrides system.

---

## 5. The Three Areas of Git

```
Working Directory  --git add-->  Staging Area (Index)  --git commit-->  Repository (.git)
 (your files)                     (what goes in the next commit)         (permanent history)
```

| Area | Meaning |
|------|---------|
| **Working directory** | The files you see and edit |
| **Staging area (index)** | A "waiting room" where you choose what goes into the next commit |
| **Repository (`.git` folder)** | The saved history of commits |

**Why a staging area?** It lets you commit **only some** changes and keep commits small and meaningful.

File states: **untracked** (new, Git does not know it) -> **modified** -> **staged** -> **committed**.

A **commit** is a **save point (snapshot)** of your project with a unique ID (hash), author, date and message.

---

## 6. Core Commands with Use Cases

| Command | What it does | When to use it |
|---------|--------------|----------------|
| `git init` | Creates a new empty repository (a hidden `.git` folder) | Start tracking an existing folder or a new project |
| `git status` | Shows branch, staged, modified and untracked files | **Constantly.** Before and after every other command |
| `git add <file>` | Moves a file's changes to the staging area | Choose what goes into the next commit |
| `git add .` | Stages all changes in the current directory | When you want everything (check `git status` first) |
| `git commit -m "message"` | Saves the staged changes as a commit | After a meaningful, working change |
| `git log` | Shows commit history | Review what happened |
| `git log --oneline` | One line per commit | Quick overview |
| `git log --oneline --graph --all` | History as a graph, all branches | Understand branches and merges |
| `git clone <url>` | Copies an existing repository (full history) to your machine | Get a project that already exists |
| `git branch` | Lists local branches (`*` marks the current one) | See where you are |
| `git branch <name>` | Creates a branch (does not switch to it) | Prepare a new line of work |
| `git checkout <branch>` | Switches to a branch | Move between branches |
| `git checkout -b <branch>` | Creates **and** switches in one step | Start new work immediately |
| `git merge <branch>` | Brings another branch's commits into the **current** branch | Combine finished work |
| `git config --global user.name/email` | Sets your identity | Once, after installing Git |

### Examples

```bash
git init
git status
git add app.txt
git commit -m "commit-1"
git log --oneline
git clone https://example.com/some/repo.git     # clone from a URL (the URL comes from a hosting service)
git branch devops
git checkout devops
git checkout -b feature-login
git merge master
```

---

## 7. Branching and Merging

A **branch** is a movable pointer to a commit. Creating one is instant and cheap, because Git does not copy files.

```
          devops
            |
 A --- B --- C
       |
     master
```

### Why branch?

- **Isolate** work: new feature, bug fix or experiment.
- Keep the main branch **stable** and always working.
- Several people can work in parallel.

### Merge direction (very important)

> **`git merge X` merges X into the branch you are currently on.**

So `git merge master` (run while on `devops`) brings `master`'s changes **into `devops`**. To bring `devops` work **into** `master`:

```bash
git checkout master
git merge devops
```

### Two kinds of merge

| Type | When it happens | Result |
|------|-----------------|--------|
| **Fast-forward** | The target branch has no new commits of its own | The pointer just moves forward. No merge commit |
| **Merge commit** | Both branches have new commits | Git creates a new commit with two parents |

### Merge conflicts

A conflict happens when **both branches changed the same lines**. Git stops and marks the file:

```
line1
<<<<<<< HEAD
from devops
=======
from master
>>>>>>> master
```

Fix it:

1. Open the file, decide what the final text should be, and **remove the markers** (`<<<<<<<`, `=======`, `>>>>>>>`).
2. `git add <file>`
3. `git commit` (finishes the merge)
4. To give up instead: `git merge --abort`

### Delete a branch after merging

```bash
git branch -d devops     # safe: refuses if not merged
git branch -D devops     # force delete (unmerged work is lost)
```

### `git checkout` vs `git switch` / `git restore`

`git checkout` does several jobs. Since **Git 2.23** the same jobs are also available as clearer commands:

| Old | Newer, clearer |
|-----|----------------|
| `git checkout <branch>` | `git switch <branch>` |
| `git checkout -b <branch>` | `git switch -c <branch>` |
| `git checkout -- <file>` (discard changes) | `git restore <file>` |

Both styles work. Class used `checkout`.

---

## 8. Hands-On Lab (with real output)

Run this in a new folder. It covers every command from class. (Output below is from a real run.)

```bash
mkdir git-lab && cd git-lab

# 1. Identity (once per machine)
git config --global user.name "Gulshan"
git config --global user.email "your@email.com"

# 2. Create a repository
git init -b master
git status
```

```
Initialized empty Git repository in .../git-lab/.git/
On branch master

No commits yet

nothing to commit (create/copy files and use "git add" to track)
```

```bash
# 3. First commit
echo "hello" > app.txt
git add app.txt
git commit -m "commit-1"
git log --oneline
```

```
[master (root-commit) dfe517e] commit-1
 1 file changed, 1 insertion(+)
 create mode 100644 app.txt
dfe517e commit-1
```

```bash
# 4. Change a file, add a new one, and look before you stage
echo "v1" > app.txt
echo "notes" > notes.txt
git status -s
git diff
```

```
 M app.txt
?? notes.txt
diff --git a/app.txt b/app.txt
-hello
+v1
```

`M` = modified, `??` = untracked.

```bash
git add .
git commit -m "commit-2: add notes"

# 5. Branches
git branch devops           # create
git branch                  # list
git checkout devops         # switch
echo "devops change" >> app.txt
git commit -am "commit-3: devops work"

# 6. Merge devops into master
git checkout master
git merge devops
```

```
  devops
* master
Switched to branch 'devops'
Switched to branch 'master'
Updating 75fd2f8..67ac2e7
Fast-forward
 app.txt | 1 +
```

```bash
# 7. Create and switch in one command, then see the graph
git checkout -b feature-x
git checkout master
git log --oneline --graph --all
```

```
* 67ac2e7 commit-3: devops work
* 75fd2f8 commit-2: add notes
* dfe517e commit-1
```

```bash
# 8. Delete finished branches
git branch -d devops feature-x
```

### Conflict practice

```bash
mkdir conflict-lab && cd conflict-lab && git init -q -b master
echo "line1" > app.txt && git add app.txt && git commit -m "commit-1"

git checkout -b devops
echo "from devops" >> app.txt && git commit -am "devops: add line"

git checkout master
echo "from master" >> app.txt && git commit -am "master: add line"

git checkout devops
git merge master          # run on devops: brings master INTO devops
```

```
Auto-merging app.txt
CONFLICT (content): Merge conflict in app.txt
Automatic merge failed; fix conflicts and then commit the result.
```

Edit `app.txt` to the final content, then:

```bash
git add app.txt
git commit -m "resolve conflict"
git log --oneline --graph --all
```

```
*   5036d88 resolve conflict
|\
| * d813a98 master: add line
* | 4ebb6c5 devops: add line
|/
* 507722b commit-1
```

### Clone practice

```bash
git clone /path/to/an/existing/repo my-copy     # a local path works as a "url" for practice
cd my-copy
git branch -a
git log --oneline
```

`git clone` copies the **whole history**, creates a connection called `origin` back to the source, and checks out the source's default branch.

---

## 9. Undo Cheat Sheet

| Situation | Command | Notes |
|-----------|---------|-------|
| Discard changes in a file (not staged) | `git restore <file>` | **Cannot be undone.** The changes are gone |
| Unstage a file (keep the changes) | `git restore --staged <file>` | Undoes `git add` |
| Fix the last commit message or add a forgotten file | `git add <file>` then `git commit --amend -m "new message"` | Only for commits **not shared yet** |
| Undo a commit **safely** (keeps history) | `git revert <commit>` | Creates a **new** commit that reverses the old one. Safe for shared work |
| Move the branch back, keep changes staged | `git reset --soft HEAD~1` | |
| Move the branch back, keep changes unstaged | `git reset HEAD~1` (mixed, the default) | |
| Move the branch back and **delete** changes | `git reset --hard HEAD~1` | **Dangerous.** Changes are lost |

Rule of thumb: **`revert` for shared history, `reset` only for your own local mistakes.**

---

## 10. Other Commonly Used Commands

| Command | Use |
|---------|-----|
| `git diff` | See unstaged changes (`git diff --staged` for staged ones) |
| `git show <commit>` | Details of one commit |
| `git stash` / `git stash pop` / `git stash list` | Temporarily shelve unfinished work, e.g. to switch branches |
| `git tag v1.0` / `git tag` | Mark a release point |
| `git rm <file>` / `git mv <old> <new>` | Delete or rename a tracked file and stage the change |
| `git branch -m <new-name>` | Rename the current branch |
| `git blame <file>` | Who last changed each line |
| `git cherry-pick <commit>` | Copy one commit onto the current branch |
| `git log --author="Gulshan"` / `git log -p` | Filter history / show changes |
| `git remote -v` | List connections to remote repositories (used from the next topic) |
| `git help <command>` or `git <command> --help` | Built-in manual |

### `.gitignore`

A file listing what Git should **not** track (secrets, logs, build output, dependencies):

```
*.log
.env
node_modules/
```

Verified in the lab: with `*.log` and `.env` listed, `git status` showed only `.gitignore` as new, and the ignored files stayed hidden.

> Warning: `.gitignore` only affects files that are **not yet tracked**. A secret that was already committed stays in history. **Never commit secrets** (passwords, API keys, `.pem` private keys).

---

## 11. Good Habits and Best Practices

- Run **`git status`** before and after every step.
- Make **small, focused commits**: one logical change each.
- Write **meaningful messages**. Prefer "Fix login timeout" over "changes" or "commit-1" (class used `commit-1` only for practice).
- Use a short, imperative subject line (about 50 characters), for example "Add backup script".
- Keep the main branch **working and stable**. Do new work on branches with clear names (`feature-login`, `fix-nginx-config`).
- Check **`git diff`** before `git add`.
- **Never commit secrets.** Use `.gitignore` and secret managers.
- Do not rewrite (`amend`, `reset`) commits that others already have.
- Commit **everything that defines your system**: scripts, Terraform, Kubernetes YAML, pipeline files.

---

## 12. master vs main

The default branch name used to be `master`. Many teams and hosting services now use **`main`**.

- Git itself still used `master` as the default in my test (Git 2.43) and printed a hint that this default is subject to change.
- You can choose the name yourself:

```bash
git config --global init.defaultBranch main    # for all new repos
git init -b main                               # for one repo
git branch -m main                             # rename an existing branch
```

The commands from class use `master`. If your repository uses `main`, simply replace the name.

---

## 13. Troubleshooting Table

| Error / symptom | Cause | Fix |
|-----------------|-------|-----|
| `Author identity unknown. Please tell me who you are.` | `user.name` and `user.email` not set | `git config --global user.name ...` and `user.email ...` |
| `fatal: not a git repository` | You are outside a repo, or never ran `git init` | `cd` into the project, or `git init` |
| `nothing to commit, working tree clean` | No changes, or you forgot to save the file | Edit a file, then `git add` and commit |
| Commit created but the change is missing | Forgot `git add` (the file was not staged) | `git status`, `git add`, commit again (or `--amend`) |
| `CONFLICT (content): Merge conflict in ...` | Same lines changed on both branches | Edit the file, `git add`, `git commit` (or `git merge --abort`) |
| `error: Your local changes would be overwritten by checkout` | Uncommitted changes clash with the target branch | Commit them, or `git stash` first |
| `error: pathspec 'x' did not match any file(s)` | Branch or file name typo | Check names with `git branch` and `git status` |
| `error: The branch 'x' is not fully merged` | `-d` refuses to delete unmerged work | Merge it, or use `-D` if you are sure |
| A file I switched branches and "lost" | It was committed only on the other branch | `git checkout <that-branch>` (the file is safe) |
| Secrets committed by mistake | No `.gitignore` before the commit | Rotate the secret immediately, then remove it from history (advanced) |

---

## 14. Cheat Sheet

```bash
# Setup
git config --global user.name "Name"
git config --global user.email "you@example.com"

# Start
git init            git clone <url>

# Daily cycle
git status
git diff
git add <file>      git add .
git commit -m "message"
git log --oneline --graph --all

# Branches
git branch                       # list
git branch <name>                # create
git checkout <name>              # switch
git checkout -b <name>           # create + switch
git merge <name>                 # merge <name> into current branch
git branch -d <name>             # delete

# Undo
git restore <file>
git restore --staged <file>
git commit --amend
git revert <commit>

# Extras
git stash / git stash pop
git tag v1.0
```

---

## 15. Key Takeaways

1. Git was created by **Linus Torvalds in 2005** after the Linux kernel lost free access to BitKeeper. It is built for speed, integrity and distributed work.
2. Git is **local and distributed**: every clone has the full history. **GitHub is a separate service** (next topic).
3. Files move through **working directory -> staging area -> repository**.
4. A **commit** is a save point. Make them small and meaningful.
5. **Branches** are cheap pointers that keep experiments away from stable code.
6. **`git merge X` merges X into the branch you are on.** Conflicts are normal and fixable.
7. Always set `user.name` and `user.email` first, run `git status` often, and **never commit secrets**.

---

## 16. Revision Questions

1. Why was Git created, and by whom?
2. What is the difference between Git and GitHub?
3. What does "distributed" mean in a version control system?
4. What are the three areas of Git, and which command moves changes between them?
5. What error appears if you commit before setting your identity?
6. What is the difference between `git branch devops` and `git checkout -b devops`?
7. You are on `devops` and run `git merge master`. Which branch gets the new commits?
8. What is the difference between a fast-forward merge and a merge commit?
9. How do you resolve a merge conflict?
10. When should you use `git revert` instead of `git reset`?
11. Why is `.gitignore` not enough if you already committed a secret?

---

## 17. What's Next

- **GitHub:** remote repositories, `git remote`, `git push`, `git pull`, forks and pull requests.

## Acknowledgements

- **Shubham Londhe** and **TrainWithShubham** for the DevOps Zero to Hero batch.
