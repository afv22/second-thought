# Second Thought

Browser extension (Firefox and Chrome) that forces users to justify visiting distracting websites.

## Motivation

I developed a bad habit of semi-consciously opening distracting sites like Reddit or HackerNews when bored. Instead of completely blocking them from my laptop, I wanted to force myself to justify the visit so I could still have access when I had a legitimate reason. This was inspired by self-approval with justification access control systems.

## Approach

A simple, configurable blocklist of sites is maintained. When the browser attempts to navigate to one of them, the user is instead directed to a page to enter a 50+ character reason. Once provided, the user continues through. The block resets after a default 15 minutes.

<p align="center">
  <img src="static/justification-page.png" alt="Justification page" width="500">
</p>


This design is not intended to be a strong block, but a way to add friction in an ecosystem designed to hook the user. Personally, this solution has been very effective at forcing me to give my browsing habits a second thought.

## Building

```sh
./build.sh
```

This produces loadable bundles in `dist/firefox` and `dist/chrome`. Load them via `about:debugging` (Firefox) or `chrome://extensions` → "Load unpacked" (Chrome).

## Releasing

`VERSION` supplies the version for both generated manifests. Building locally requires Python 3 and Bash. Push a `vMAJOR.MINOR.PATCH` tag on the release commit. CI checks the tag against `VERSION`, submits the Firefox bundle for listed AMO review, then records the submission as a Forgejo release. Chrome publishing is paused.

### One-time setup

Set the Forgejo Actions secret `SA_TOKEN` to a 1Password service account token with read access to the following fields.

| 1Password reference | Value |
| --- | --- |
| `op://ci-second-thought/mozilla-jwt/issuer` | AMO JWT issuer |
| `op://ci-second-thought/mozilla-jwt/secret` | AMO JWT secret |
| `op://ci-common/forgejo-release-token/password` | Forgejo token with repository write access to Second Thought |

Use an Ubuntu runner with Bash, Python 3, curl and jq.

### Cut an update

Choose a version greater than the highest version already uploaded to **either** store or released in Forgejo. Commit the new `VERSION` with the changes and push the release commit. From that commit run

```sh
tag="v$(cat VERSION)"
RELEASE_TAG="$tag" ./build.sh
git tag "$tag"
git push origin "$tag"
```

Keep release tags immutable. If a submission fails, check the AMO dashboard for the tagged version before retrying. If a rejected package needs changes, use a new version.
