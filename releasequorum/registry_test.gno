package releasequorum

import (
	"strings"
	"testing"

	"gno.land/p/nt/uassert/v0"
)

const (
	artifact      = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
	otherArtifact = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
	evidence      = "cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"
)

var (
	owner   = address("g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e")
	build   = address("g1ah5zkz2q8hnkaqkwcgzp0eq23d6ugn85pesxcs")
	rollout = address("g1ud4wy4730nwq36nkeeyprydvjgnqs4wn5qquex")
	support = address("g10sdl6h4sq2ypr2h0plze0q7rm6au3c6z7hsggh")
	roster  = string(build) + "," + string(rollout) + "," + string(support)
)

func TestExactFingerprintThroughQuorumWithdrawalAndRevocation(cur realm, t *testing.T) {
	slug, version := "weather-widget", "v1.4.1"
	if Check(owner, slug, version, artifact) {
		t.Fatal("unknown project cleared")
	}

	testing.SetRealm(testing.NewUserRealm(owner))
	id := RegisterProject(cross(cur), slug, 2, roster)
	Propose(cross(cur), slug, version, artifact)
	testing.SetRealm(testing.NewUserRealm(build))
	Approve(cross(cur), owner, slug, version, artifact, evidence)
	if Check(owner, slug, version, artifact) {
		t.Fatal("one approval cleared a two-reviewer quorum")
	}
	testing.SetRealm(testing.NewUserRealm(rollout))
	Approve(cross(cur), owner, slug, version, artifact, evidence)
	if !Check(owner, slug, version, artifact) {
		t.Fatal("two approvals should clear the exact artifact")
	}
	if Check(owner, slug, version, otherArtifact) || Check(owner, slug, "v1.4.2", artifact) {
		t.Fatal("a different build or version inherited approval")
	}
	if !strings.Contains(Render(id+"/"+version), "Ready for rollout") {
		t.Fatal("the receipt should show the live quorum")
	}

	Withdraw(cross(cur), owner, slug, version)
	if Check(owner, slug, version, artifact) || !strings.Contains(Render(id+"/"+version), "Withdrawn") {
		t.Fatal("withdrawing an approval should block rollout and remain visible")
	}
	testing.SetRealm(testing.NewUserRealm(support))
	Approve(cross(cur), owner, slug, version, artifact, evidence)
	if !Check(owner, slug, version, artifact) {
		t.Fatal("the third reviewer should be able to restore quorum")
	}
	testing.SetRealm(testing.NewUserRealm(owner))
	Revoke(cross(cur), slug, version, "build-mismatch")
	if Check(owner, slug, version, artifact) || !strings.Contains(Render(id+"/"+version), "Build fingerprint mismatch") {
		t.Fatal("revocation must close the receipt and show why")
	}
	testing.SetRealm(testing.NewUserRealm(rollout))
	uassert.AbortsWithMessage(t, cur, "release is revoked", func() {
		Approve(cross(cur), owner, slug, version, artifact, evidence)
	})
	testing.SetRealm(testing.NewUserRealm(build))
	uassert.AbortsWithMessage(t, cur, "release is revoked", func() {
		Withdraw(cross(cur), owner, slug, version)
	})
	testing.SetRealm(testing.NewUserRealm(owner))
	Propose(cross(cur), slug, "v1.4.2", artifact)
	if Check(owner, slug, "v1.4.2", artifact) {
		t.Fatal("reusing identical bytes on a new version must require new approvals")
	}
}

func TestInvalidRosterAndDuplicateProject(cur realm, t *testing.T) {
	const slug = "invalid-roster"
	testing.SetRealm(testing.NewUserRealm(owner))
	uassert.AbortsWithMessage(t, cur, "choose a quorum of at least two within a roster of at most eight", func() {
		RegisterProject(cross(cur), slug, 1, roster)
	})
	uassert.AbortsWithMessage(t, cur, "reviewers must be distinct and exclude the maintainer", func() {
		RegisterProject(cross(cur), slug, 2, string(owner)+","+string(build))
	})
	uassert.AbortsWithMessage(t, cur, "reviewers must be distinct and exclude the maintainer", func() {
		RegisterProject(cross(cur), slug, 2, string(build)+","+string(build))
	})
	uassert.AbortsWithMessage(t, cur, "reviewers must be lowercase g1 wallet addresses", func() {
		RegisterProject(cross(cur), slug, 2, string(build)+",g1invalid")
	})
	RegisterProject(cross(cur), slug, 2, roster)
	uassert.AbortsWithMessage(t, cur, "project already exists", func() {
		RegisterProject(cross(cur), slug, 2, roster)
	})
}

func TestUnexpectedSignerAndBadProposal(cur realm, t *testing.T) {
	const slug = "signer-test"
	const version = "v1.0.0"
	testing.SetRealm(testing.NewUserRealm(owner))
	RegisterProject(cross(cur), slug, 2, roster)
	uassert.AbortsWithMessage(t, cur, "use a 64-character lowercase SHA-256 digest", func() {
		Propose(cross(cur), slug, version, "not-a-hash")
	})
	Propose(cross(cur), slug, version, artifact)
	uassert.AbortsWithMessage(t, cur, "version already exists", func() {
		Propose(cross(cur), slug, version, otherArtifact)
	})
	uassert.AbortsWithMessage(t, cur, "caller is not a reviewer for this project", func() {
		Approve(cross(cur), owner, slug, version, artifact, evidence)
	})
	testing.SetRealm(testing.NewCodeRealm("gno.land/r/demo/relay"))
	uassert.AbortsWithMessage(t, cur, "submit a direct wallet call", func() {
		Approve(cross(cur), owner, slug, version, artifact, evidence)
	})
	testing.SetRealm(testing.NewUserRealm(build))
	uassert.AbortsWithMessage(t, cur, "artifact digest differs from proposal", func() {
		Approve(cross(cur), owner, slug, version, otherArtifact, evidence)
	})
	uassert.AbortsWithMessage(t, cur, "use a 64-character lowercase SHA-256 of the review evidence", func() {
		Approve(cross(cur), owner, slug, version, artifact, "")
	})
	Approve(cross(cur), owner, slug, version, artifact, evidence)
	uassert.AbortsWithMessage(t, cur, "reviewer already approved this release", func() {
		Approve(cross(cur), owner, slug, version, artifact, evidence)
	})
	if Check(owner, slug, version, artifact) {
		t.Fatal("rejected approvals must leave the release below quorum")
	}
}

func TestMaintainerScopeAndUnknownPath(cur realm, t *testing.T) {
	const slug = "common-name"
	testing.SetRealm(testing.NewUserRealm(owner))
	first := RegisterProject(cross(cur), slug, 2, roster)
	Propose(cross(cur), slug, "v1", artifact)
	testing.SetRealm(testing.NewUserRealm(support))
	second := RegisterProject(cross(cur), slug, 2, string(build)+","+string(rollout))
	if first == second || strings.Contains(Render(second), "v1") {
		t.Fatal("project names should be scoped by maintainer address")
	}
	if got := Render(first + "/wrong"); !strings.Contains(got, "Receipt not found") {
		t.Fatalf("unknown version should render a clear recovery path, got %s", got)
	}
}
