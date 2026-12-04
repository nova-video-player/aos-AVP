# Upstepping Java/JitPack dependencies

Reference for bumping a Java dependency that Gradle consumes through JitPack.
JSch and jUPnP are the worked examples. Nova previously carried a JSch fork with
SFTP read-ahead changes, but that patch is now merged upstream, so Nova consumes
the upstream Maven Central release. jUPnP still needs a Nova-only patch, so its
fork is published from an immutable JitPack tag. The fork procedure applies to
any dependency that still needs a Nova-only patch.

This is the Java counterpart to [UPSTEP_NATIVE.md](UPSTEP_NATIVE.md). Gradle
dependency and Android Gradle Plugin upgrades are separate; see
[GRADLE_UPGRADE.md](../GRADLE_UPGRADE.md).

## Scope

JitPack dependencies are declared in a module `build.gradle` with:

```groovy
maven { url = 'https://jitpack.io' }
```

The JSch dependency is currently pinned in `FileCoreLibrary/build.gradle` to
the upstream Maven Central artifact:

```groovy
api 'com.github.mwiede:jsch:2.28.9'
```

Use a JitPack fork only while Nova carries a patch that is not upstream. The
historical JSch fork coordinate maps to the GitHub repository and tag:

| Part | Value |
| --- | --- |
| Group | `com.github.nova-video-player` |
| Artifact | `jsch-mwiede` (the GitHub repository name) |
| Version | `jsch-<version>-readahead<N>` (the GitHub tag) |

Local checkouts under `external/` are reference trees only. Gradle does not
build them. When a fork is still needed, the source of truth is the fork tag
that JitPack builds; do not update `external/jsch` or
`external/jsch-mwiede-nova` for that purpose.

jUPnP is pinned in `MediaLib/build.gradle` to the Nova JitPack fork:

```groovy
api 'com.github.nova-video-player.jupnp:org.jupnp:3.0.6-nova1'
api 'com.github.nova-video-player.jupnp:org.jupnp.support:3.0.6-nova1'
api 'com.github.nova-video-player.jupnp:org.jupnp.android:3.0.6-nova1'
```

The fork exists for the `AndroidNetworkAddressFactory` static-logger fix
(issue #1993); upstream 3.0.6 does not contain it. The coordinate maps to:

| Part | Value |
| --- | --- |
| Group | `com.github.nova-video-player.jupnp` |
| Artifacts | `org.jupnp`, `org.jupnp.support`, `org.jupnp.android` |
| Version | `<upstream>-nova<N>` (the GitHub tag) |
| Upstream | `https://github.com/jupnp/jupnp` |
| Fork | `ssh://git@github.com/nova-video-player/jupnp` |
| Scratch checkout | `ext/jupnp-nova` |

Use `ext/jupnp-nova` for publishing. `external/jupnp-nova` is only a reference
tree, even though it may contain the same remotes and branches.

## Local fork checkout

Only needed while Nova carries a fork-only patch. Use a scratch clone under the
workspace-level `ext/` directory. It is not part of any `repo` project and must
not be committed.

All commands below run from the workspace root unless noted.

First-time setup:

```bash
cd /Users/marc/Documents/git/nova-share
mkdir -p ext
git clone ssh://git@github.com/nova-video-player/jsch-mwiede ext/jsch-nova
git -C ext/jsch-nova remote add upstream https://github.com/mwiede/jsch
git -C ext/jsch-nova fetch upstream --tags
git -C ext/jsch-nova switch --track origin/sftp-readahead
```

The local directory name `jsch-nova` has no effect on the JitPack coordinate.
The GitHub repository is still `jsch-mwiede`.

Branch and tag layout:

- `master` mirrors the upstream release baseline. The fork's `origin/master` is
  stale and must be synced before the feature branch is rebased.
- `sftp-readahead` historically contained only the Nova SFTP read-ahead
  patches. Those patches are now upstream, so the branch is retired for current
  builds.
- The `jsch-*-readahead*` tags point at commits on `sftp-readahead`, not at
  `master`; they remain for the old published artifacts.
- If the Nova PR is merged upstream, the release tag already contains the
  patches. The feature branch becomes redundant; use the upstream artifact
  instead of publishing another `-readahead` tag.

## How JitPack resolves the pin

- JitPack builds `com.github.<owner>:<repo>:<tag>` from the GitHub tag.
- A tag is an immutable build input. Create a new tag for every published
  change; never move or reuse an existing one.
- JitPack may cache a tag build. If a tag was already requested, use a new tag
  rather than trying to invalidate the old one.
- After the new tag is available, update the Gradle coordinate and refresh the
  dependency if Gradle has cached the old one:

  ```bash
  ./gradlew --refresh-dependencies :FileCoreLibrary:compileDebugJavaWithJavac
  ```

## Upstep procedure

1. **Refresh the fork and upstream.**

   ```bash
   git -C ext/jsch-nova fetch origin --prune --tags
   git -C ext/jsch-nova fetch upstream --prune --tags
   git -C ext/jsch-nova switch sftp-readahead
   git -C ext/jsch-nova pull --ff-only origin sftp-readahead
   ```

2. **Choose the upstream target, identify the fork base, and sync `master`.**

   ```bash
   target=jsch-2.28.9   # replace with the chosen upstream release tag
   git -C ext/jsch-nova tag --list 'jsch-*' --sort=-version:refname | head
   base=$(git -C ext/jsch-nova merge-base origin/sftp-readahead "$target")
   git -C ext/jsch-nova describe --tags --always "$base"

   git -C ext/jsch-nova switch master
   git -C ext/jsch-nova pull --ff-only origin master
   git -C ext/jsch-nova merge --ff-only "$target"
   ```

   Sync `master` to the upstream **release tag** being upstepped, not to
   `upstream/master`, so the eventual fork tag contains released upstream code
   plus only the Nova patches. Use `upstream/master` only for a deliberate
   snapshot of unreleased upstream work. Keep this local until you confirm a
   fork tag is still needed; if the patch is already upstream, do not push the
   fork `master`.

   `--ff-only` is intentional. If it fails, the fork's `master` has diverged
   from upstream; stop and inspect instead of forcing or resetting it.

   The current fork base can be ahead of its last release tag, so use `base` as
   the rebase cut-off rather than assuming the old release tag is the fork
   point.

3. **Review the upstream changes.**

   ```bash
   git -C ext/jsch-nova log --oneline "$base".."$target"
   git -C ext/jsch-nova diff --stat "$base".."$target"
   git -C ext/jsch-nova diff "$base".."$target" -- src/main/java
   ```

   Read the upstream release notes for every release between the old base and
   the target. Check:

   - public API and behavior changes;
   - security fixes and certificate/host-key handling changes;
   - required Java and Maven versions;
   - Android compatibility of the produced JAR;
   - changed upstream tests that the fork's patches may conflict with.

   JSch uses a base `--release 8` compilation plus multi-release JAR entries.
   Verify the target still builds the Java version Android consumes, and check
   the generated artifact rather than assuming the CI JDK is the minimum.

4. **Rebase only the Nova patches onto the updated `master`.**

   Check the [merged-upstream case](#if-the-nova-patch-was-merged-upstream)
   first. If a fork tag is still needed, push the synced `master` and rebase:

   ```bash
   git -C ext/jsch-nova push origin master
   git -C ext/jsch-nova switch sftp-readahead
   git -C ext/jsch-nova rebase --onto master "$base"
   ```

   This replays the commits after the old fork base, which are the Nova
   read-ahead changes, onto the upstream release baseline now held by `master`.
   It drops the old upstream history. If the rebase conflicts because the Nova
   PR was merged upstream, stop and use the merged-upstream case instead of
   resolving the same change twice.

   Resolve genuine Nova-only conflicts in `Channel.java`, `Session.java`, and
   related SFTP code as needed:

   ```bash
   git -C ext/jsch-nova diff --name-only --diff-filter=U
   # edit the conflicted files
   git -C ext/jsch-nova add <files>
   git -C ext/jsch-nova rebase --continue
   ```

5. **Verify that no upstream or Nova change was lost.**

   ```bash
   git -C ext/jsch-nova log --oneline master..HEAD
   git -C ext/jsch-nova diff --stat master..HEAD
   ```

   The log should contain only the Nova SFTP read-ahead commits. It should not
   contain upstream merges or unrelated Nova work.

6. **Build and test the fork.**

   Use the JDK and Maven versions in `.sdkmanrc` (currently Java 25 and Maven
   3.10.0 for newer upstream releases).

   ```bash
   (cd ext/jsch-nova && ./mvnw -B -V -e verify -DskipTests=true -DskipITs=true)
   (cd ext/jsch-nova && ./mvnw -B test)
   ```

   Run the integration tests when they are available in the environment; they
   cover SFTP and host-key behavior that the fork changes touch.

7. **Tag and publish the JitPack build input.**

   Name the tag from the upstream target, with a fresh read-ahead suffix:

   ```bash
   new_tag="${target}-readahead"
   git -C ext/jsch-nova tag "$new_tag"
   git -C ext/jsch-nova push --force-with-lease origin sftp-readahead
   git -C ext/jsch-nova push origin "$new_tag"
   ```

   Rebasing rewrites `sftp-readahead`, so pushing it requires
   `--force-with-lease`. Never force-push `master` or the upstream remote.

   For example, for upstream `jsch-2.28.9` the first tag is
   `jsch-2.28.9-readahead`. If more than one tag is needed on the same upstream
   base, use `-readahead2`, `-readahead3`, and so on. Never overwrite a tag that
   Gradle may already reference.

8. **Update the Gradle pin and build the consumer.**

   Edit `FileCoreLibrary/build.gradle`:

   ```groovy
   api 'com.github.nova-video-player:jsch-mwiede:jsch-2.28.9-readahead'
   ```

   Then compile the module that consumes JSch:

   ```bash
   (cd Video && ./gradlew :FileCoreLibrary:compileDebugJavaWithJavac)
   ```

   Finish with the normal app build for the release variant being tested.

9. **Smoke-test the behavior the fork exists for.**

   Exercise SFTP listing, upload and download, especially with large files and
   slow links. The read-ahead changes adjust local packet/window sizing, so a
   compile-only check is not enough.

10. **Commit the pin.**

    ```bash
    git -C FileCoreLibrary add build.gradle
    git -C FileCoreLibrary commit -m "upstep jsch to $new_tag"
    ```

    Keep the Gradle pin in its own focused commit. The fork tag is published
    from `ext/jsch-nova`; `ext/` itself is not part of the workspace commit.

### If the Nova patch was merged upstream

A merged PR can make the rebase conflict or replay commits that upstream
already contains. Check before resolving conflicts:

```bash
git -C ext/jsch-nova log --oneline master --grep='<PR title>'
git -C ext/jsch-nova diff --stat master..sftp-readahead -- src/main/java
```

For the JSch read-ahead work, the merged upstream commit is:

```text
53f016a Expose local SFTP window/packet size setters as public (#1145)
```

If the upstream log contains the PR and the feature branch is only an older
copy of the same change, do not force the old commits through the rebase:

```bash
# only if a rebase is in progress
git -C ext/jsch-nova rebase --abort

# make the feature branch match the release baseline, or retire it
git -C ext/jsch-nova switch sftp-readahead
git -C ext/jsch-nova reset --hard master
```

The old `jsch-2.28.7-readahead*` tags keep the previously published commits
reachable. Do not create a new `-readahead` tag when upstream already contains
the same code.

Update Gradle to the upstream artifact instead:

```groovy
api 'com.github.mwiede:jsch:2.28.9'
```

Then compile and smoke-test as usual. The JitPack repository entry can stay in
`build.gradle` because other dependencies may still use it.

## jUPnP fork procedure

jUPnP uses the same fork lifecycle with different branch and tag names:

- `main` mirrors `upstream/main`, which is development and may be a later
  snapshot than the latest release.
- `nova` carries only the Nova patch plus `jitpack.yml`.
- `fixCrash` is an older untagged duplicate of the logger fix; do not publish
  from it.
- Published tags use `<upstream>-nova<N>`, for example `3.0.5-nova3` and
  `3.0.6-nova1`. Treat every published tag as immutable.

Because upstream `main` is not the release baseline, base the fork tag on the
upstream **release tag** (`3.0.6`), not on `upstream/main`. This keeps the
JitPack artifact on released code plus only the Nova commits.

First-time setup:

```bash
cd /Users/marc/Documents/git/nova-share
mkdir -p ext
git clone ssh://git@github.com/nova-video-player/jupnp ext/jupnp-nova
git -C ext/jupnp-nova remote add upstream https://github.com/jupnp/jupnp
git -C ext/jupnp-nova fetch upstream --tags
git -C ext/jupnp-nova switch --track origin/nova
```

Upstep to a new upstream release:

```bash
target=3.0.6
old_base=abe712bb   # the fork's previous upstream base
git -C ext/jupnp-nova fetch origin --prune --tags
git -C ext/jupnp-nova fetch upstream --prune --tags
git -C ext/jupnp-nova switch nova
git -C ext/jupnp-nova pull --ff-only origin nova
git -C ext/jupnp-nova rebase --onto "$target" "$old_base"
git -C ext/jupnp-nova log --oneline "$target"..HEAD
git -C ext/jupnp-nova diff --stat "$target"..HEAD
```

The rebase should replay only the Nova commits. For 3.0.6 that is the static
logger change and the `jitpack.yml` wrapper/Maven pin. Check whether upstream
already contains the logger fix before resolving any conflict:

```bash
git -C ext/jupnp-nova show "$target":bundles/org.jupnp.android/src/main/java/org/jupnp/android/AndroidNetworkAddressFactory.java \
  | rg 'private static final Logger logger'
```

If upstream is static, stop and use the upstream Maven Central artifact instead
of publishing another fork tag.

Build with the JDK JitPack uses (Java 17 currently):

```bash
export JAVA_HOME=$(/usr/libexec/java_home -v 17)
(cd ext/jupnp-nova && ./mvnw -B -DskipTests -Dmaven.javadoc.skip=true install)
(cd ext/jupnp-nova && ./mvnw -B test)
```

Create and publish the new immutable tag:

```bash
new_tag="${target}-nova1"
git -C ext/jupnp-nova tag -a "$new_tag" -m "jUPnP $target with static AndroidNetworkAddressFactory logger"
git -C ext/jupnp-nova push --force-with-lease origin nova
git -C ext/jupnp-nova push origin "$new_tag"
```

`nova` is rewritten by the rebase, so it needs `--force-with-lease`. Never
force-push `master`/`main` or the upstream remote, and never move a published
tag. If a second build is needed on the same upstream release, use `-nova2`,
`-nova3`, and so on.

JitPack builds on first artifact request. Monitor:

```bash
curl -sS 'https://jitpack.io/com/github/nova-video-player/jupnp/3.0.6-nova1/build.log' | tail
curl -sS -o /dev/null -w '%{http_code}\n' \
  'https://jitpack.io/com/github/nova-video-player/jupnp/org.jupnp/3.0.6-nova1/org.jupnp-3.0.6-nova1.jar'
```

Then update all three pins in `MediaLib/build.gradle`, refresh and compile:

```bash
(cd Video && JAVA_HOME=$(/usr/libexec/java_home -v 17) \
  ./gradlew --refresh-dependencies :MediaLib:compileDebugJavaWithJavac)
```

Keep the Jetty pin at `9.2.30.v20200428`: jUPnP 3.0.6 compiles against Jetty
9.4.58, but Nova pins Jetty explicitly because Jetty >= 9.3 requires
`LongAdder` and breaks the `minSdk 23` floor. Finally smoke-test UPnP discovery
and the network-share browser; a compile-only check is not enough.

## Checklist

- [ ] Upstream release notes reviewed for every skipped release.
- [ ] Checked whether the Nova PR is already merged upstream.
- [ ] If merged: feature branch retired and upstream Maven Central artifact used.
- [ ] If not merged: fork `master` fast-forwarded to the target release tag and
      pushed.
- [ ] If not merged: fork rebased with `git rebase --onto master "$base"`.
- [ ] If not merged: `git log master..HEAD` shows only Nova patches.
- [ ] Maven build and tests pass with the required JDK.
- [ ] If not merged: new immutable fork tag pushed.
- [ ] If not merged: JitPack build succeeds and the artifact resolves.
- [ ] `FileCoreLibrary/build.gradle` or all jUPnP pins in `MediaLib/build.gradle`
      updated.
- [ ] Android compile and the affected smoke test pass.
- [ ] Gradle pin committed separately from unrelated changes.

## Common mistakes

- Building or editing `external/jsch` or `external/jsch-mwiede-nova`; Gradle
  uses the JitPack artifact, not those directories.
- Rebasing onto the stale fork `master` without first syncing it to the target
  release tag.
- Syncing `master` to `upstream/master` and then tagging a release; that
  includes post-release upstream commits in the JitPack build.
- Rebasing from the old release tag instead of the actual fork base, which can
  duplicate upstream commits.
- Resolving conflicts by hand when the Nova PR is already merged upstream; the
  correct result is usually to drop the redundant feature commits and use the
  upstream release.
- Publishing a new `-readahead` tag when upstream already contains the same
  code; it creates a redundant artifact.
- Reusing `jsch-2.28.7-readahead3` after changing the fork; JitPack will not
  rebuild it as a new artifact.
- Forgetting to push the tag after pushing `sftp-readahead`; JitPack resolves
  the tag, not the branch.
- Force-pushing `master`; it should only fast-forward to the upstream release
  tag.
- Assuming a newer JSch will work on Android without checking the JAR's class
  versions and running the Android compile.
- Basing a jUPnP fork tag on `upstream/main`; use the upstream release tag so the
  artifact does not include post-release development.
- Publishing from `external/jupnp-nova` instead of the `ext/jupnp-nova` scratch
  clone.
- Moving or reusing a jUPnP `-nova<N>` tag; JitPack treats tags as immutable.
