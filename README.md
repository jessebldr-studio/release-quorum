# Release Quorum

Release Quorum gives a team a public answer to a narrow question. Can we roll out these exact bytes?

A maintainer pins the artifact's SHA-256 and opens review. Each reviewer signs the same fingerprint and records a SHA-256 of their review evidence. Other realms can check the current decision before they act. A withdrawn approval can drop the count below quorum. A revocation closes the version permanently.

## Try the testnet demo

1. Open the [project directory](https://onyx.testnets.gno.land/r/g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/releasequorum). Choose **weather-widget** to see the review policy and releases.
2. Open a release receipt. The first section gives the current decision and the exact artifact fingerprint. The reviewer list shows which approvals count.
3. Open the [Rollout Desk](https://onyx.testnets.gno.land/r/g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/rollout). It reads the registry directly. A past rollout receipt stays visible after the current decision changes.

The demo uses testnet keys that represent the maintainer and reviewers. Each key signs its own transaction.

Watch the [53-second screen demo](demo/release-quorum.mp4) or inspect [the signed walkthrough](PROOF.md).

## Review a release

1. Open **Register a project**. Pick a slug and set a quorum of two to eight reviewers. Enter their testnet addresses as a comma-separated list. The maintainer has a separate role. The roster and threshold are fixed for that project.
2. Compute `sha256sum path/to/artifact`. Open **Propose a release** on the project page and enter the version and its 64-character lowercase fingerprint.
3. Review the artifact and keep the review evidence where your team can access it. Compute its SHA-256. The release receipt's **Approve this fingerprint** link carries the pinned fingerprint. Enter the evidence hash and sign with the reviewer key.
4. To take back an approval, open **Withdraw approval**. To close the version as maintainer, use **Revoke release**. Publish a new version for the replacement.

The registry binds the decision to the exact bytes. Consumers still need to fetch the artifact, compute its fingerprint, and choose the maintainer they trust. A fingerprint alone tells you nothing about the contents of the underlying review.

## Integrate a realm

Call `releasequorum.Check(maintainer, slug, version, digest)` before the operation you intend to authorize. Pass your configured maintainer address and the digest of the artifact you intend to use. The read returns a boolean and writes no state. Unknown proposals, a different digest, insufficient active approvals, and revoked versions all return false.

The Rollout Desk calls `Check` in the same transaction as its write. See [the consumer](rollout/rollout.gno) and [the registry](releasequorum/registry.gno).

## Run the tests

Install [Gno v1.8.1](https://github.com/gnolang/gno/releases/tag/v1.8.1) with the matching `GNOROOT`. From this directory, run

```sh
gno lint ./...
gno test -v ./...
```

The tests exercise distinct signers, wrong fingerprints, repeat approvals, withdrawals, revocation, a second version, and project ownership. The consumer test imports the real registry and runs the same check used by both testnet realms.
