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

`VERSION` supplies the version for both generated manifests. Building locally requires Python 3 and Bash. Push a `vMAJOR.MINOR.PATCH` tag on the release commit to submit the two bundles. Each job checks the tag against `VERSION` before uploading. Once both submissions succeed, CI creates a Forgejo release for the same tag. Each marketplace controls its own review and availability date.

### One-time setup

- Firefox requires an existing listed AMO add-on for the Gecko ID in the manifest. If the add-on has only been distributed as an unlisted XPI, complete its first public listing and licensing details in AMO. Set the Forgejo Actions secrets `AMO_API_KEY` and `AMO_API_SECRET` to the AMO JWT issuer and secret.
- Chrome requires an existing store item and an OAuth client with the Chrome Web Store API enabled. Set `CWS_CLIENT_ID`, `CWS_CLIENT_SECRET`, and `CWS_REFRESH_TOKEN` for a publisher account authorized with the `https://www.googleapis.com/auth/chromewebstore` scope. Set `CWS_PUBLISHER_ID` and `CWS_ITEM_ID` to the publisher and extension IDs from the developer dashboard.
- Set `FORGEJO_RELEASE_TOKEN` to a token with repository write access for this repository. Use an Ubuntu runner with Bash, Python 3, curl, jq and zip.

### Cut an update

Choose a version greater than the highest version already uploaded to **either** store or released in Forgejo. Commit the new `VERSION` with the changes and push the release commit. From that commit run

```sh
tag="v$(cat VERSION)"
RELEASE_TAG="$tag" ./build.sh
git tag "$tag"
git push origin "$tag"
```

Keep release tags immutable and finish one submission before starting the next. If one job fails, check the corresponding store dashboard for the tagged version before retrying failed jobs. A lost response can leave a submission pending even when CI reports failure. If both stores already accepted the version, recover the Forgejo release for the original tag. If a rejected package needs changes, use a new version in both stores.
